package vn.hcmute.management.dto;

import org.springframework.web.multipart.MultipartFile;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Form thêm/sửa Category. Ảnh có thể nhập URL (images) hoặc chọn file (imageFile). */
public class CategoryForm {

    private Long id;

    @NotBlank(message = "Vui lòng nhập tên Category")
    @Size(max = 100, message = "Tên Category tối đa 100 ký tự")
    private String name;

    @Size(max = 255, message = "Đường dẫn ảnh tối đa 255 ký tự")
    private String images;

    @Size(max = 500, message = "Mô tả tối đa 500 ký tự")
    private String description;

    @NotNull(message = "Vui lòng chọn trạng thái")
    private Boolean status = Boolean.TRUE;

    private MultipartFile imageFile;

    public boolean isNew() {
        return id == null;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getImages() { return images; }
    public void setImages(String images) { this.images = images; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public Boolean getStatus() { return status; }
    public void setStatus(Boolean status) { this.status = status; }
    public MultipartFile getImageFile() { return imageFile; }
    public void setImageFile(MultipartFile imageFile) { this.imageFile = imageFile; }
}
