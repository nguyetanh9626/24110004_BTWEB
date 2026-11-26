package vn.hcmute.management.repository;

import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import vn.hcmute.management.entity.User;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByUsernameIgnoreCase(String username);

    Optional<User> findByEmailIgnoreCase(String email);

    boolean existsByUsernameIgnoreCase(String username);

    boolean existsByEmailIgnoreCase(String email);

    boolean existsByUsernameIgnoreCaseAndIdNot(String username, Long id);

    boolean existsByEmailIgnoreCaseAndIdNot(String email, Long id);

    /** Số tài khoản ADMIN còn đang hoạt động. */
    long countByRole_NameAndEnabledTrue(String roleName);

    long countByRole_Name(String roleName);

    /** Tìm kiếm User theo username, họ tên hoặc email + phân trang tại database. */
    @Query("SELECT u FROM User u WHERE u.username LIKE CONCAT('%', :keyword, '%') "
            + "OR u.fullName LIKE CONCAT('%', :keyword, '%') "
            + "OR u.email LIKE CONCAT('%', :keyword, '%')")
    Page<User> search(@Param("keyword") String keyword, Pageable page);
}
