package vn.hcmute.management.service;

import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import vn.hcmute.management.entity.Category;

public interface CategoryService {

    Page<Category> findAll(Pageable pageable);

    Page<Category> findByNameContaining(String keyword, Pageable page);

    Page<Category> findActive(String keyword, Pageable page);

    long count();

    long countActive();

    Optional<Category> findById(Long id);

    boolean existsById(Long id);

    boolean existsByName(String name, Long excludeId);

    <S extends Category> S save(S entity);

    void deleteById(Long id);
}
