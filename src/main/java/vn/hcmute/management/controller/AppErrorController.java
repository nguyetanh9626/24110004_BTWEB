package vn.hcmute.management.controller;

import org.springframework.boot.webmvc.error.ErrorController;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;

/** Trang lỗi (404, 500, ...) hiển thị bằng JSP thay cho Whitelabel. */
@Controller
public class AppErrorController implements ErrorController {

    @RequestMapping("/error")
    public String error(HttpServletRequest request, ModelMap model) {
        Object statusAttr = request.getAttribute(RequestDispatcher.ERROR_STATUS_CODE);
        int status = statusAttr instanceof Integer i ? i : 500;
        HttpStatus httpStatus = HttpStatus.resolve(status);
        model.addAttribute("status", status);
        model.addAttribute("title", switch (status) {
            case 403 -> "Bạn không có quyền truy cập";
            case 404 -> "Không tìm thấy trang";
            case 400 -> "Yêu cầu không hợp lệ";
            default -> httpStatus != null && httpStatus.is4xxClientError() ? "Yêu cầu không hợp lệ" : "Lỗi hệ thống";
        });
        return "error/error";
    }

    /**
     * Trang báo không đủ quyền. Spring Security forward tới đây khi bị AccessDenied, giữ nguyên method
     * của request gốc (có thể là POST), nên nhận mọi method và trả về mã 403.
     */
    @RequestMapping("/403")
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public String accessDenied(ModelMap model) {
        model.addAttribute("status", 403);
        model.addAttribute("title", "Bạn không có quyền truy cập");
        return "error/error";
    }
}
