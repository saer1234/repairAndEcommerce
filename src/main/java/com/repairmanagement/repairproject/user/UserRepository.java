package com.repairmanagement.repairproject.user;

import java.util.Optional;
import java.util.List;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Page;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import com.repairmanagement.repairproject.company.CompanyMember;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmailIgnoreCase(String email);
    boolean existsByEmailIgnoreCase(String email);

    @Query("""
        SELECT u FROM User u
        WHERE :term = '' OR LOWER(u.fullName) LIKE LOWER(CONCAT('%', :term, '%'))
          OR LOWER(u.email) LIKE LOWER(CONCAT('%', :term, '%'))
        """)
    Page<User> searchPlatformUsers(@Param("term") String term, Pageable pageable);

    @Query("""
        SELECT u FROM User u WHERE u.active = true AND u.platformRole = :role
        AND NOT EXISTS (SELECT m.id FROM CompanyMember m WHERE m.user = u AND m.active = true)
        AND (LOWER(u.fullName) LIKE LOWER(CONCAT('%', :term, '%'))
             OR LOWER(u.email) LIKE LOWER(CONCAT('%', :term, '%')))
        ORDER BY u.fullName, u.id
        """)
    List<User> findEligibleRepairClients(@Param("role") PlatformRole role,
                                          @Param("term") String term, Pageable pageable);

    /**
     * V34.1: bounded MySQL lookup for the in-person sales customer picker.
     * Explicit SQL avoids relying on JPQL function translation in this endpoint.
     * Only active CLIENT accounts without active memberships are eligible.
     */
    @Query(value = """
        SELECT u.*
        FROM users u
        WHERE u.active = 1
          AND u.platform_role = 'CLIENT'
          AND NOT EXISTS (
              SELECT 1 FROM company_members m
              WHERE m.user_id = u.id AND m.active = 1
          )
          AND (
              u.full_name LIKE CONCAT('%', :term, '%')
              OR u.email LIKE CONCAT('%', :term, '%')
          )
        ORDER BY u.full_name, u.id
        LIMIT 20
        """, nativeQuery = true)
    List<User> findEligibleManualSaleClients(@Param("term") String term);
}
