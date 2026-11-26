package vn.hcmute.management.controller;

import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import jakarta.validation.Valid;
import vn.hcmute.management.dto.RegisterForm;
import vn.hcmute.management.exception.BusinessException;
import vn.hcmute.management.security.RoleBasedSuccessHandler;
import vn.hcmute.management.service.UserService;

/**
 * Đăng nhập / đăng ký. Việc xác thực (POST /login) và đăng xuất (POST /logout)
 * do Spring Security xử lý theo cấu hình trong SecurityConfig.
 */
@Controller
public class AuthController {

    private final UserService userService;

    public AuthController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping("/login")
    public String login() {
        String redirect = redirectIfLoggedIn();
        return redirect != null ? redirect : "auth/login";
    }

    @GetMapping("/register")
    public String registerForm(ModelMap model) {
        String redirect = redirectIfLoggedIn();
        if (redirect != null) {
            return redirect;
        }
        model.addAttribute("registerForm", new RegisterForm());
        return "auth/register";
    }

    @PostMapping("/register")
    public String register(@Valid @ModelAttribute("registerForm") RegisterForm form, BindingResult result,
            RedirectAttributes redirect) {
        if (form.getPassword() != null && !form.getPassword().equals(form.getConfirmPassword())) {
            result.rejectValue("confirmPassword", "match", "Mật khẩu xác nhận không khớp");
        }
        if (!result.hasFieldErrors("username") && userService.existsByUsername(form.getUsername(), null)) {
            result.rejectValue("username", "duplicate", "Tên đăng nhập đã tồn tại");
        }
        if (!result.hasFieldErrors("email") && userService.existsByEmail(form.getEmail(), null)) {
            result.rejectValue("email", "duplicate", "Email đã được sử dụng");
        }
        if (result.hasErrors()) {
            return "auth/register";
        }
        try {
            userService.register(form);
        } catch (BusinessException e) {
            result.reject("register", e.getMessage());
            return "auth/register";
        }
        redirect.addFlashAttribute("message", "Đăng ký tài khoản thành công! Vui lòng đăng nhập.");
        redirect.addFlashAttribute("registeredUsername", form.getUsername().trim());
        return "redirect:/login";
    }

    private String redirectIfLoggedIn() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.isAuthenticated() && !(auth instanceof AnonymousAuthenticationToken)) {
            return "redirect:" + RoleBasedSuccessHandler.targetUrl(auth);
        }
        return null;
    }
}
