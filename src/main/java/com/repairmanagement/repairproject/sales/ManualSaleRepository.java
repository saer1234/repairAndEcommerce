package com.repairmanagement.repairproject.sales;

import java.util.List;
import java.time.LocalDate;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ManualSaleRepository extends JpaRepository<ManualSale, Long> {
    List<ManualSale> findByCompany_IdOrderByPurchaseDateDescIdDesc(Long companyId);
    List<ManualSale> findByCompany_IdAndPurchaseDateBetween(Long companyId, LocalDate from, LocalDate to);
    List<ManualSale> findByCompany_IdAndPurchaseDateBetweenOrderByPurchaseDateDescIdDesc(Long companyId, LocalDate from, LocalDate to);
}
