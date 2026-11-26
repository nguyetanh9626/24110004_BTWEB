package vn.hcmute.management.service.impl;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import vn.hcmute.management.exception.BusinessException;
import vn.hcmute.management.service.FileStorageService;

@Service
public class FileStorageServiceImpl implements FileStorageService {

    private static final Set<String> ALLOWED_EXT = Set.of("jpg", "jpeg", "png", "gif", "webp", "svg");

    private final Path uploadDir;

    public FileStorageServiceImpl(@Value("${app.upload-dir:uploads}") String uploadDir) throws IOException {
        this.uploadDir = Paths.get(uploadDir).toAbsolutePath().normalize();
        Files.createDirectories(this.uploadDir);
    }

    public Path getUploadDir() {
        return uploadDir;
    }

    @Override
    public String storeImage(MultipartFile file) {
        String original = StringUtils.cleanPath(file.getOriginalFilename() == null ? "" : file.getOriginalFilename());
        String ext = StringUtils.getFilenameExtension(original);
        if (ext == null || !ALLOWED_EXT.contains(ext.toLowerCase(Locale.ROOT))) {
            throw new BusinessException("Chỉ chấp nhận file ảnh: " + String.join(", ", ALLOWED_EXT));
        }
        String contentType = file.getContentType();
        if (contentType == null || !contentType.startsWith("image/")) {
            throw new BusinessException("File tải lên không phải là ảnh");
        }
        String storedName = UUID.randomUUID() + "." + ext.toLowerCase(Locale.ROOT);
        Path target = uploadDir.resolve(storedName).normalize();
        try (InputStream in = file.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            throw new BusinessException("Không thể lưu file ảnh: " + e.getMessage());
        }
        return storedName;
    }

    @Override
    public void deleteIfUploaded(String storedName) {
        if (!StringUtils.hasText(storedName) || storedName.contains("/") || storedName.contains("\\")) {
            return;
        }
        try {
            Path p = uploadDir.resolve(storedName).normalize();
            if (p.startsWith(uploadDir)) {
                Files.deleteIfExists(p);
            }
        } catch (IOException ignored) {
            // không ảnh hưởng nghiệp vụ chính
        }
    }
}
