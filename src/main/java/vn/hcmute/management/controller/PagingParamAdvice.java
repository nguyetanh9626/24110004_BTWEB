package vn.hcmute.management.controller;

import java.util.Map;
import java.util.Set;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.util.UriComponentsBuilder;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Xử lý an toàn khi URL truyền page/size không phải số (vd page=abc, size=abc, page=99999999999).
 * Controller vẫn giữ tham số Optional&lt;Integer&gt; như tài liệu; khi không đổi được kiểu dữ liệu,
 * chuyển hướng về đúng danh sách đó, bỏ tham số sai và GIỮ NGUYÊN từ khóa tìm kiếm + các tham số hợp lệ.
 */
@ControllerAdvice(assignableTypes = { CategoryController.class, UserController.class, HomeController.class })
public class PagingParamAdvice {

    private static final Set<String> PAGING_PARAMS = Set.of("page", "size");

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ModelAndView handleTypeMismatch(MethodArgumentTypeMismatchException ex, HttpServletRequest request,
            HttpServletResponse response) {
        if (PAGING_PARAMS.contains(ex.getName())) {
            String path = request.getRequestURI().substring(request.getContextPath().length());
            UriComponentsBuilder target = UriComponentsBuilder.fromPath(path);
            for (Map.Entry<String, String[]> e : request.getParameterMap().entrySet()) {
                if (!e.getKey().equals(ex.getName())) {
                    target.queryParam(e.getKey(), (Object[]) e.getValue());
                }
            }
            return new ModelAndView("redirect:" + target.build().encode().toUriString());
        }
        // Tham số khác sai kiểu (vd /admin/categories/edit/abc) -> trang lỗi 400
        response.setStatus(HttpStatus.BAD_REQUEST.value());
        ModelAndView mav = new ModelAndView("error/error");
        mav.addObject("status", 400);
        mav.addObject("title", "Yêu cầu không hợp lệ");
        return mav;
    }
}
