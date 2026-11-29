package vn.hcmute.management.controller;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.core.MethodParameter;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.servlet.ModelAndView;

class PagingParamAdviceTest {

    private final PagingParamAdvice advice = new PagingParamAdvice();

    private static MethodArgumentTypeMismatchException mismatch(String name, String value) {
        return new MethodArgumentTypeMismatchException(value, Integer.class, name, (MethodParameter) null,
                new NumberFormatException(value));
    }

    @Test
    void invalidPageRedirectsAndKeepsKeywordAndSize() {
        MockHttpServletRequest req = new MockHttpServletRequest("GET", "/admin/categories/searchpaginated");
        req.addParameter("name", "Máy tính");
        req.addParameter("size", "5");
        req.addParameter("page", "abc");

        ModelAndView mav = advice.handleTypeMismatch(mismatch("page", "abc"), req, new MockHttpServletResponse());

        assertThat(mav.getViewName())
                .startsWith("redirect:/admin/categories/searchpaginated?")
                .contains("name=M%C3%A1y%20t%C3%ADnh")
                .contains("size=5")
                .doesNotContain("page=");
    }

    @Test
    void invalidSizeRedirectsWithoutSize() {
        MockHttpServletRequest req = new MockHttpServletRequest("GET", "/admin/users/searchpaginated");
        req.addParameter("keyword", "admin");
        req.addParameter("size", "abc");

        ModelAndView mav = advice.handleTypeMismatch(mismatch("size", "abc"), req, new MockHttpServletResponse());

        assertThat(mav.getViewName()).isEqualTo("redirect:/admin/users/searchpaginated?keyword=admin");
    }

    @Test
    void otherInvalidParameterReturns400ErrorPage() {
        MockHttpServletRequest req = new MockHttpServletRequest("GET", "/admin/categories/edit/abc");
        MockHttpServletResponse res = new MockHttpServletResponse();

        ModelAndView mav = advice.handleTypeMismatch(mismatch("id", "abc"), req, res);

        assertThat(res.getStatus()).isEqualTo(400);
        assertThat(mav.getViewName()).isEqualTo("error/error");
        assertThat(mav.getModel()).containsEntry("status", 400);
    }
}
