package vn.hcmute.management.controller;

import java.security.Principal;

import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

import jakarta.servlet.http.HttpServletRequest;
import vn.hcmute.management.entity.User;
import vn.hcmute.management.service.UserService;

/** Đưa thông tin tài khoản đang đăng nhập vào model để header/sidebar (decorator) hiển thị. */
@ControllerAdvice
public class GlobalModelAdvice {

    private final UserService userService;

    public GlobalModelAdvice(UserService userService) {
        this.userService = userService;
    }

    /** URI gốc của request (dùng để tô sáng menu đang chọn trong decorator). */
    @ModelAttribute("currentUri")
    public String currentUri(HttpServletRequest request) {
        String uri = request.getRequestURI().substring(request.getContextPath().length());
        return uri.isEmpty() ? "/" : uri;
    }

    @ModelAttribute("currentUser")
    public User currentUser(Principal principal) {
        if (principal == null) {
            return null;
        }
        return userService.findByUsername(principal.getName()).orElse(null);
    }
}
