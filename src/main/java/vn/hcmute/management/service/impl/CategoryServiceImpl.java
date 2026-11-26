package vn.hcmute.management.service.impl;

import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import vn.hcmute.management.entity.Category;
import vn.hcmute.management.repository.CategoryRepository;
import vn.hcmute.management.service.CategoryService;

@Service
public class CategoryServiceImpl implements CategoryService {

    private final CategoryRepository categoryRepository;

    public CategoryServiceImpl(CategoryRepository categoryRepository) {
        this.categoryRepository = categoryRepository;
    }

    @Override
    public Page<Category> findAll(Pageable pageable) {
        return categoryRepository.findAll(pageable);
    }

    @Override
    public Page<Category> findByNameContaining(String keyword, Pageable page) {
        return categoryRepository.findByNameContaining(keyword, page);
    }

    @Override
    public Page<Category> findActive(String keyword, Pageable page) {
        if (StringUtils.hasText(keyword)) {
            return categoryRepository.findByStatusTrueAndNameContaining(keyword.trim(), page);
        }
        return categoryRepository.findByStatusTrue(page);
    }

    @Override
    public long count() {
        return categoryRepository.count();
    }

    @Override
    public long countActive() {
        return categoryRepository.countByStatusTrue();
    }

    @Override
    public Optional<Category> findById(Long id) {
        return categoryRepository.findById(id);
    }

    @Override
    public boolean existsById(Long id) {
        return categoryRepository.existsById(id);
    }

    @Override
    public boolean existsByName(String name, Long excludeId) {
        String trimmed = name == null ? "" : name.trim();
        return excludeId == null
                ? categoryRepository.existsByNameIgnoreCase(trimmed)
                : categoryRepository.existsByNameIgnoreCaseAndIdNot(trimmed, excludeId);
    }

    @Override
    @Transactional
    public <S extends Category> S save(S entity) {
        return categoryRepository.save(entity);
    }

    @Override
    @Transactional
    public void deleteById(Long id) {
        categoryRepository.deleteById(id);
    }
}
