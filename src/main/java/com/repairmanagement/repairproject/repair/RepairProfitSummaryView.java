package com.repairmanagement.repairproject.repair;

import java.math.BigDecimal;

public record RepairProfitSummaryView(
    Long companyId, String currencyCode, int completedOrDeliveredRepairs,
    BigDecimal laborRevenue, BigDecimal partsRevenue,
    BigDecimal laborCost, BigDecimal partsCost,
    BigDecimal estimatedGrossProfit, BigDecimal discounts
) {
    /** Legacy constructor for existing uses without an invoice discount. */
    public RepairProfitSummaryView(Long companyId, String currencyCode, int completedOrDeliveredRepairs,
        BigDecimal laborRevenue, BigDecimal partsRevenue, BigDecimal laborCost, BigDecimal partsCost,
        BigDecimal estimatedGrossProfit) {
        this(companyId, currencyCode, completedOrDeliveredRepairs, laborRevenue, partsRevenue,
            laborCost, partsCost, estimatedGrossProfit, BigDecimal.ZERO);
    }
}
