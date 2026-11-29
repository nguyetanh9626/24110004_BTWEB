package vn.hcmute.management.controller;

import java.security.Principal;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.util.StringUtils;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import jakarta.validation.Valid;
import vn.hcmute.management.dto.ProfileForm;
import vn.hcmute.management.entity.Category;
import vn.hcmute.management.entity.User;
import vn.hcmute.management.exception.BusinessException;
import vn.hcmute.management.service.CategoryService;
import vn.hcmute.management.service.UserService;

/**
 * Các trang dành cho người dùng (role USER, ADMIN cũng xem được).
 */
@Controller
public class HomeController {

    private final CategoryService categoryService;
    private final UserService userService;

    public HomeController(CategoryService categoryService, UserService userService) {
        this.categoryService = categoryService;
        this.userService = userService;
    }

    /** Trang chủ công khai (theo tài liệu: return "web/home"). */
    @GetMapping("/")
    public String home(ModelMap model) {
        model.addAttribute("categories",
                categoryService.findActive(null, PageRequest.of(0, 6, Sort.by("name"))).getContent());
        model.addAttribute("totalCategories", categoryService.countActive());
        return "web/home";
    }

    /** Trang chủ USER sau khi đăng nhập. */
    @GetMapping("/home")
    public String userHome(ModelMap model) {
        model.addAttribute("categories",
                categoryService.findActive(null, PageRequest.of(0, 8, Sort.by("name"))).getContent());
        model.addAttribute("totalCategories", categoryService.countActive());
        return "web/user-home";
    }

    /** USER xem danh mục đang hoạt động (chỉ đọc) có tìm kiếm + phân trang. */
    @GetMapping("/categories")
    public String categories(ModelMap model,
            @RequestParam(name = "name", required = false) String name,
            @RequestParam("page") Optional<Integer> page,
            @RequestParam("size") Optional<Integer> size) {
        int currentPage = PageSizes.normalizePage(page.orElse(1));
        int pageSize = PageSizes.normalize(size.orElse(3), 3);
        Pageable pageable = PageRequest.of(currentPage - 1, pageSize, Sort.by("name"));
        Page<Category> resultPage = categoryService.findActive(name, pageable);
        // Trang vượt quá tổng số trang -> trang cuối (hoặc trang 1 nếu không có dữ liệu)
        if (currentPage > 1 && currentPage > resultPage.getTotalPages()) {
            currentPage = Math.max(1, resultPage.getTotalPages());
            pageable = PageRequest.of(currentPage - 1, pageSize, Sort.by("name"));
            resultPage = categoryService.findActive(name, pageable);
        }
        if (StringUtils.hasText(name)) {
            model.addAttribute("name", name);
        }
        int totalPages = resultPage.getTotalPages();
        if (totalPages > 0) {
            int start = Math.max(1, currentPage - 2);
            int end = Math.min(currentPage + 2, totalPages);
            List<Integer> pageNumbers = IntStream.rangeClosed(start, end).boxed().collect(Collectors.toList());
            model.addAttribute("pageNumbers", pageNumbers);
        }
        model.addAttribute("categoryPage", resultPage);
        return "web/categories";
    }

    @GetMapping("/profile")
    public String profile(Principal principal, ModelMap model) {
        User user = userService.findByUsername(principal.getName()).orElseThrow();
        ProfileForm form = new ProfileForm();
        form.setFullName(user.getFullName());
        model.addAttribute("profileForm", form);
        return "web/profile";
    }

    @PostMapping("/profile")
    public String updateProfile(Principal principal,
            @Valid @ModelAttribute("profileForm") ProfileForm form, BindingResult result,
            RedirectAttributes redirect) {
        if (StringUtils.hasText(form.getNewPassword())) {
            if (form.getNewPassword().length() < 6) {
                result.rejectValue("newPassword", "size", "Mật khẩu mới phải từ 6 ký tự");
            }
            if (!form.getNewPassword().equals(form.getConfirmPassword())) {
                result.rejectValue("confirmPassword", "match", "Mật khẩu xác nhận không khớp");
            }
        }
        if (result.hasErrors()) {
            return "web/profile";
        }
        try {
            userService.updateProfile(principal.getName(), form);
        } catch (BusinessException e) {
            result.rejectValue("currentPassword", "invalid", e.getMessage());
            return "web/profile";
        }
        redirect.addFlashAttribute("message", "Cập nhật thông tin cá nhân thành công");
        redirect.addFlashAttribute("messageType", "success");
        return "redirect:/profile";
    }
}
