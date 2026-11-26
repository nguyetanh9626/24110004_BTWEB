package vn.hcmute.management.controller;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;

import vn.hcmute.management.entity.Role;
import vn.hcmute.management.service.CategoryService;
import vn.hcmute.management.service.UserService;

/** Trang chủ ADMIN (Dashboard). */
@Controller
@RequestMapping("/admin")
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    private final CategoryService categoryService;
    private final UserService userService;

    public AdminController(CategoryService categoryService, UserService userService) {
        this.categoryService = categoryService;
        this.userService = userService;
    }

    @GetMapping({ "", "/", "/dashboard" })
    public String dashboard(ModelMap model) {
        model.addAttribute("totalCategories", categoryService.count());
        model.addAttribute("activeCategories", categoryService.countActive());
        model.addAttribute("totalUsers", userService.count());
        model.addAttribute("totalAdmins", userService.countByRole(Role.ADMIN));
        model.addAttribute("latestUsers",
                userService.findAll(PageRequest.of(0, 5, Sort.by(Sort.Direction.DESC, "createdAt"))).getContent());
        model.addAttribute("latestCategories",
                categoryService.findAll(PageRequest.of(0, 5, Sort.by(Sort.Direction.DESC, "createdAt"))).getContent());
        return "admin/dashboard";
    }
}
