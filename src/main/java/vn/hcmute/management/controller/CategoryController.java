package vn.hcmute.management.controller;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.util.StringUtils;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import jakarta.validation.Valid;
import vn.hcmute.management.dto.CategoryForm;
import vn.hcmute.management.entity.Category;
import vn.hcmute.management.exception.BusinessException;
import vn.hcmute.management.service.CategoryService;
import vn.hcmute.management.service.FileStorageService;

/**
 * CRUD Category trong role ADMIN + tìm kiếm & phân trang (theo tài liệu).
 */
@Controller
@RequestMapping("/admin/categories")
@PreAuthorize("hasRole('ADMIN')") // kiểm tra quyền ở backend, bổ sung cho cấu hình URL trong SecurityConfig
public class CategoryController {

    private final CategoryService categoryServive;
    private final FileStorageService fileStorageService;

    public CategoryController(CategoryService categoryService, FileStorageService fileStorageService) {
        this.categoryServive = categoryService;
        this.fileStorageService = fileStorageService;
    }

    @GetMapping({ "", "/" })
    public String index() {
        return "redirect:/admin/categories/searchpaginated";
    }

    /**
     * Tìm kiếm + phân trang. Viết theo hàm search() trong tài liệu:
     * nhận name/page/size, PageRequest.of(), Sort.by("name"), tính pageNumbers, truyền sang JSP bằng ModelMap.
     */
    @RequestMapping("/searchpaginated")
    public String search(ModelMap model,
            @RequestParam(name = "name", required = false) String name,
            @RequestParam("page") Optional<Integer> page,
            @RequestParam("size") Optional<Integer> size) {

        int count = (int) categoryServive.count();
        int currentPage = PageSizes.normalizePage(page.orElse(1));
        int pageSize = PageSizes.normalize(size.orElse(3), 3);

        Pageable pageable = PageRequest.of(currentPage - 1, pageSize, Sort.by("name"));
        Page<Category> resultPage = null;

        if (StringUtils.hasText(name)) {
            name = name.trim();
            resultPage = categoryServive.findByNameContaining(name, pageable);
            model.addAttribute("name", name);
        } else {
            resultPage = categoryServive.findAll(pageable);
        }

        // Trang yêu cầu vượt quá tổng số trang (vd page=999, vừa xóa bản ghi cuối, hoặc tìm không có kết quả)
        // -> lấy trang cuối cùng (hoặc trang 1 nếu không có dữ liệu)
        if (currentPage > 1 && currentPage > resultPage.getTotalPages()) {
            currentPage = Math.max(1, resultPage.getTotalPages());
            pageable = PageRequest.of(currentPage - 1, pageSize, Sort.by("name"));
            resultPage = StringUtils.hasText(name)
                    ? categoryServive.findByNameContaining(name, pageable)
                    : categoryServive.findAll(pageable);
        }

        int totalPages = resultPage.getTotalPages();
        if (totalPages > 0) {
            int start = Math.max(1, currentPage - 2);
            int end = Math.min(currentPage + 2, totalPages);
            if (totalPages > count) {
                if (end == totalPages) start = end - count;
                else if (start == 1) end = start + count;
            }
            List<Integer> pageNumbers = IntStream.rangeClosed(start, end)
                    .boxed()
                    .collect(Collectors.toList());
            model.addAttribute("pageNumbers", pageNumbers);
        }
        model.addAttribute("categoryPage", resultPage);
        model.addAttribute("pageSizes", PageSizes.OPTIONS);
        return "admin/category/list";
    }

    @GetMapping("/add")
    public String add(ModelMap model) {
        model.addAttribute("category", new CategoryForm());
        return "admin/category/add";
    }

    @GetMapping("/edit/{id}")
    public String edit(@PathVariable("id") Long id, ModelMap model, RedirectAttributes redirect) {
        Optional<Category> opt = categoryServive.findById(id);
        if (opt.isEmpty()) {
            flash(redirect, "danger", "Không tìm thấy Category có ID = " + id);
            return "redirect:/admin/categories/searchpaginated";
        }
        Category entity = opt.get();
        CategoryForm form = new CategoryForm();
        form.setId(entity.getId());
        form.setName(entity.getName());
        form.setImages(entity.getImages());
        form.setDescription(entity.getDescription());
        form.setStatus(entity.getStatus());
        model.addAttribute("category", form);
        model.addAttribute("currentImageUrl", entity.getImageUrl());
        return "admin/category/edit";
    }

    /** Lưu khi thêm mới hoặc cập nhật. */
    @PostMapping("/save")
    public String save(@Valid @ModelAttribute("category") CategoryForm form, BindingResult result,
            ModelMap model, RedirectAttributes redirect) {
        String view = form.isNew() ? "admin/category/add" : "admin/category/edit";

        Category entity;
        if (form.isNew()) {
            entity = new Category();
        } else {
            Optional<Category> opt = categoryServive.findById(form.getId());
            if (opt.isEmpty()) {
                flash(redirect, "danger", "Không tìm thấy Category có ID = " + form.getId());
                return "redirect:/admin/categories/searchpaginated";
            }
            entity = opt.get();
            model.addAttribute("currentImageUrl", entity.getImageUrl());
        }

        if (!result.hasFieldErrors("name") && categoryServive.existsByName(form.getName(), form.getId())) {
            result.rejectValue("name", "duplicate", "Tên Category đã tồn tại");
        }
        String imageUrl = form.getImages() == null ? "" : form.getImages().trim();
        if (StringUtils.hasText(imageUrl) && !(imageUrl.startsWith("http://") || imageUrl.startsWith("https://")
                || imageUrl.startsWith("/static/") || imageUrl.startsWith("/uploads/") || !imageUrl.contains("/"))) {
            result.rejectValue("images", "invalid", "Đường dẫn ảnh phải bắt đầu bằng http://, https:// hoặc /static/");
        }
        if (result.hasErrors()) {
            model.addAttribute("message", "Lưu thất bại, vui lòng kiểm tra lại dữ liệu");
            model.addAttribute("messageType", "danger");
            return view;
        }

        String oldImages = entity.getImages();
        try {
            if (form.getImageFile() != null && !form.getImageFile().isEmpty()) {
                entity.setImages(fileStorageService.storeImage(form.getImageFile()));
            } else if (StringUtils.hasText(imageUrl)) {
                entity.setImages(imageUrl);
            } else if (form.isNew()) {
                entity.setImages(null);
            }
        } catch (BusinessException e) {
            result.rejectValue("imageFile", "invalid", e.getMessage());
            model.addAttribute("message", "Lưu thất bại: " + e.getMessage());
            model.addAttribute("messageType", "danger");
            return view;
        }

        entity.setName(form.getName().trim());
        entity.setDescription(StringUtils.hasText(form.getDescription()) ? form.getDescription().trim() : null);
        entity.setStatus(form.getStatus());
        categoryServive.save(entity);

        if (oldImages != null && !oldImages.equals(entity.getImages())) {
            fileStorageService.deleteIfUploaded(oldImages);
        }
        flash(redirect, "success", form.isNew()
                ? "Thêm Category \"" + entity.getName() + "\" thành công"
                : "Cập nhật Category \"" + entity.getName() + "\" thành công");
        return "redirect:/admin/categories/searchpaginated";
    }

    /** Xóa theo ID (POST + CSRF). Giữ lại từ khóa / trang / size để quay về đúng vị trí danh sách. */
    @PostMapping("/delete/{id}")
    public String delete(@PathVariable("id") Long id,
            @RequestParam(name = "name", required = false) String name,
            @RequestParam(name = "page", required = false) Integer page,
            @RequestParam(name = "size", required = false) Integer size,
            RedirectAttributes redirect) {
        Optional<Category> opt = categoryServive.findById(id);
        if (opt.isEmpty()) {
            flash(redirect, "danger", "Xóa thất bại: không tồn tại Category có ID = " + id);
        } else {
            Category c = opt.get();
            categoryServive.deleteById(id);
            fileStorageService.deleteIfUploaded(c.getImages());
            flash(redirect, "success", "Đã xóa Category \"" + c.getName() + "\"");
        }
        if (StringUtils.hasText(name)) redirect.addAttribute("name", name);
        if (page != null) redirect.addAttribute("page", page);
        if (size != null) redirect.addAttribute("size", size);
        return "redirect:/admin/categories/searchpaginated";
    }

    private void flash(RedirectAttributes redirect, String type, String message) {
        redirect.addFlashAttribute("message", message);
        redirect.addFlashAttribute("messageType", type);
    }
}
