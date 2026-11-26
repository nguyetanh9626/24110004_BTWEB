package vn.hcmute.management.exception;

/** Lỗi nghiệp vụ, thông điệp được hiển thị trực tiếp cho người dùng. */
public class BusinessException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    public BusinessException(String message) {
        super(message);
    }
}
