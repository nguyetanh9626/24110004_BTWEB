package vn.hcmute.management.service;

import org.springframework.web.multipart.MultipartFile;

public interface FileStorageService {

    /** Lưu file ảnh và trả về tên file đã lưu (dùng làm giá trị cột images). */
    String storeImage(MultipartFile file);

    /** Xóa file đã upload (bỏ qua nếu giá trị là URL hoặc đường dẫn tĩnh). */
    void deleteIfUploaded(String storedName);
}
