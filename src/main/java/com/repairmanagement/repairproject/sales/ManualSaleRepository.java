package com.repairmanagement.repairproject.sales;

import java.util.List;
import java.time.LocalDate;
import java.util.Optional;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ManualSaleRepository extends JpaRepository<ManualSale, Long> {
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from ManualSale s where s.id = :saleId and s.company.id = :companyId")
    Optional<ManualSale> lockForPaymentUpdate(@Param("companyId") Long companyId,
                                               @Param("saleId") Long saleId);
    List<ManualSale> findByCompany_IdOrderByPurchaseDateDescIdDesc(Long companyId);
    List<ManualSale> findByCompany_IdAndPurchaseDateBetween(Long companyId, LocalDate from, LocalDate to);
    List<ManualSale> findByCompany_IdAndPurchaseDateBetweenOrderByPurchaseDateDescIdDesc(Long companyId, LocalDate from, LocalDate to);
}
