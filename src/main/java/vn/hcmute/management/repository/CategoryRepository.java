package vn.hcmute.management.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import vn.hcmute.management.entity.Category;

@Repository
public interface CategoryRepository extends JpaRepository<Category, Long> {

    /** Tìm kiếm theo tên + phân trang (theo tài liệu). Spring Data sinh câu LIKE + OFFSET/FETCH ở database. */
    Page<Category> findByNameContaining(String keyword, Pageable page);

    /** Danh mục đang hoạt động, dùng cho trang người dùng. */
    Page<Category> findByStatusTrue(Pageable page);

    Page<Category> findByStatusTrueAndNameContaining(String keyword, Pageable page);

    boolean existsByNameIgnoreCase(String name);

    boolean existsByNameIgnoreCaseAndIdNot(String name, Long id);

    long countByStatusTrue();
}
