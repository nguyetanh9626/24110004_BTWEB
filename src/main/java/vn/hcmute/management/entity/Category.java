package vn.hcmute.management.entity;

import java.time.LocalDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;

@Entity
@Table(name = "categories")
public class Category {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "name", nullable = false, unique = true, length = 100)
    private String name;

    /**
     * Ảnh: URL đầy đủ (http...), đường dẫn tĩnh (/static/...) hoặc tên file đã upload (nằm trong thư mục uploads).
     */
    @Column(name = "images", length = 255)
    private String images;

    @Column(name = "description", length = 500)
    private String description;

    /** true = Hoạt động, false = Ẩn */
    @Column(name = "status", nullable = false)
    private Boolean status = Boolean.TRUE;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
        if (status == null) {
            status = Boolean.TRUE;
        }
    }

    /** Đường dẫn dùng trực tiếp trong thẻ img của JSP. */
    public String getImageUrl() {
        if (images == null || images.isBlank()) {
            return null;
        }
        if (images.startsWith("http://") || images.startsWith("https://") || images.startsWith("/")) {
            return images;
        }
        return "/uploads/" + images;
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
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
