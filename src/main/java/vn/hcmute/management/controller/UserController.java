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
import vn.hcmute.management.dto.UserForm;
import vn.hcmute.management.entity.Role;
import vn.hcmute.management.entity.User;
import vn.hcmute.management.exception.BusinessException;
import vn.hcmute.management.service.UserService;

/**
 * CRUD tài khoản User trong role ADMIN + tìm kiếm (username / họ tên / email) & phân trang.
 */
@Controller
@RequestMapping("/admin/users")
@PreAuthorize("hasRole('ADMIN')")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping({ "", "/" })
    public String index() {
        return "redirect:/admin/users/searchpaginated";
    }

    @RequestMapping("/searchpaginated")
    public String search(ModelMap model,
            @RequestParam(name = "keyword", required = false) String keyword,
            @RequestParam("page") Optional<Integer> page,
            @RequestParam("size") Optional<Integer> size) {

        int count = (int) userService.count();
        int currentPage = PageSizes.normalizePage(page.orElse(1));
        int pageSize = PageSizes.normalize(size.orElse(5), 5);

        Pageable pageable = PageRequest.of(currentPage - 1, pageSize, Sort.by("username"));
        Page<User> resultPage;

        if (StringUtils.hasText(keyword)) {
            keyword = keyword.trim();
            resultPage = userService.search(keyword, pageable);
            model.addAttribute("keyword", keyword);
        } else {
            resultPage = userService.findAll(pageable);
        }

        // Trang vượt quá tổng số trang -> trang cuối (hoặc trang 1 nếu không có dữ liệu)
        if (currentPage > 1 && currentPage > resultPage.getTotalPages()) {
            currentPage = Math.max(1, resultPage.getTotalPages());
            pageable = PageRequest.of(currentPage - 1, pageSize, Sort.by("username"));
            resultPage = StringUtils.hasText(keyword) ? userService.search(keyword, pageable)
                    : userService.findAll(pageable);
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
        model.addAttribute("userPage", resultPage);
        model.addAttribute("pageSizes", PageSizes.OPTIONS);
        return "admin/user/list";
    }

    @GetMapping("/add")
    public String add(ModelMap model) {
        model.addAttribute("userForm", new UserForm());
        model.addAttribute("roles", userService.findAllRoles());
        return "admin/user/add";
    }

    @GetMapping("/edit/{id}")
    public String edit(@PathVariable("id") Long id, ModelMap model, RedirectAttributes redirect) {
        Optional<User> opt = userService.findById(id);
        if (opt.isEmpty()) {
            flash(redirect, "danger", "Không tìm thấy tài khoản có ID = " + id);
            return "redirect:/admin/users/searchpaginated";
        }
        User u = opt.get();
        UserForm form = new UserForm();
        form.setId(u.getId());
        form.setFullName(u.getFullName());
        form.setUsername(u.getUsername());
        form.setEmail(u.getEmail());
        form.setRoleName(u.getRole().getName());
        form.setEnabled(u.getEnabled());
        model.addAttribute("userForm", form);
        model.addAttribute("roles", userService.findAllRoles());
        return "admin/user/edit";
    }

    @PostMapping("/save")
    public String save(@Valid @ModelAttribute("userForm") UserForm form, BindingResult result,
            Principal principal, ModelMap model, RedirectAttributes redirect) {
        String view = form.isNew() ? "admin/user/add" : "admin/user/edit";
        model.addAttribute("roles", userService.findAllRoles());

        if (!form.isNew() && userService.findById(form.getId()).isEmpty()) {
            flash(redirect, "danger", "Không tìm thấy tài khoản có ID = " + form.getId());
            return "redirect:/admin/users/searchpaginated";
        }
        if (!Role.ADMIN.equals(form.getRoleName()) && !Role.USER.equals(form.getRoleName())) {
            result.rejectValue("roleName", "invalid", "Quyền không hợp lệ");
        }
        boolean hasPassword = StringUtils.hasText(form.getPassword());
        if (form.isNew() && !hasPassword) {
            result.rejectValue("password", "required", "Vui lòng nhập mật khẩu");
        }
        if (hasPassword && form.getPassword().length() < 6) {
            result.rejectValue("password", "size", "Mật khẩu phải từ 6 ký tự");
        }
        if (hasPassword && !form.getPassword().equals(form.getConfirmPassword())) {
            result.rejectValue("confirmPassword", "match", "Mật khẩu xác nhận không khớp");
        }
        if (!result.hasFieldErrors("username") && userService.existsByUsername(form.getUsername(), form.getId())) {
            result.rejectValue("username", "duplicate", "Tên đăng nhập đã tồn tại");
        }
        if (!result.hasFieldErrors("email") && userService.existsByEmail(form.getEmail(), form.getId())) {
            result.rejectValue("email", "duplicate", "Email đã được sử dụng");
        }
        if (result.hasErrors()) {
            model.addAttribute("message", "Lưu thất bại, vui lòng kiểm tra lại dữ liệu");
            model.addAttribute("messageType", "danger");
            return view;
        }

        try {
            User saved = form.isNew() ? userService.createByAdmin(form)
                    : userService.updateByAdmin(form, principal.getName());
            flash(redirect, "success", (form.isNew() ? "Thêm" : "Cập nhật") + " tài khoản \""
                    + saved.getUsername() + "\" thành công");
        } catch (BusinessException e) {
            model.addAttribute("message", e.getMessage());
            model.addAttribute("messageType", "danger");
            return view;
        }
        return "redirect:/admin/users/searchpaginated";
    }

    @PostMapping("/delete/{id}")
    public String delete(@PathVariable("id") Long id, Principal principal,
            @RequestParam(name = "keyword", required = false) String keyword,
            @RequestParam(name = "page", required = false) Integer page,
            @RequestParam(name = "size", required = false) Integer size,
            RedirectAttributes redirect) {
        try {
            String username = userService.findById(id).map(User::getUsername).orElse(null);
            userService.deleteByAdmin(id, principal.getName());
            flash(redirect, "success", "Đã xóa tài khoản \"" + username + "\"");
        } catch (BusinessException e) {
            flash(redirect, "danger", "Xóa thất bại: " + e.getMessage());
        }
        if (StringUtils.hasText(keyword)) redirect.addAttribute("keyword", keyword);
        if (page != null) redirect.addAttribute("page", page);
        if (size != null) redirect.addAttribute("size", size);
        return "redirect:/admin/users/searchpaginated";
    }

    private void flash(RedirectAttributes redirect, String type, String message) {
        redirect.addFlashAttribute("message", message);
        redirect.addFlashAttribute("messageType", type);
    }
}
