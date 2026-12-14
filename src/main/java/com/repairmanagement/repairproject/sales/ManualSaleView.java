package com.repairmanagement.repairproject.sales;

import java.math.BigDecimal;
import com.repairmanagement.repairproject.finance.DiscountType;
import java.time.LocalDate;
import java.time.LocalDateTime;

public record ManualSaleView(Long id, Long itemId, String customerName, Long customerUserId, String itemName,
    String itemSku, int quantity, LocalDate purchaseDate, BigDecimal unitSellingPrice,
    BigDecimal totalSellingPrice, BigDecimal unitCostPrice, BigDecimal totalCostPrice,
    BigDecimal grossProfit, String currencyCode,
    Long recordedByUserId, LocalDateTime recordedAt,
    ManualSalePaymentStatus paymentStatus, LocalDateTime paidAt,
    BigDecimal subtotalBeforeDiscount, DiscountType discountType,
    BigDecimal discountValue, BigDecimal discountAmount) {

    public static ManualSaleView of(ManualSale sale) {
        return new ManualSaleView(sale.getId(), sale.getItem().getId(), sale.getCustomerName(),
            sale.getCustomerUser() == null ? null : sale.getCustomerUser().getId(),
            sale.getItemNameSnapshot(), sale.getItemSkuSnapshot(), sale.getQuantity(),
            sale.getPurchaseDate(), sale.getUnitSellingPrice(),
            sale.getTotalSellingPrice(),
            sale.getUnitCostPrice(),
            sale.getUnitCostPrice().multiply(BigDecimal.valueOf(sale.getQuantity())),
            sale.getTotalSellingPrice().subtract(
                sale.getUnitCostPrice().multiply(BigDecimal.valueOf(sale.getQuantity()))),
            sale.getCurrencyCode(),
            sale.getRecordedBy().getId(), sale.getRecordedAt(),
            sale.getPaymentStatus(), sale.getPaidAt(), sale.getSubtotalBeforeDiscount(),
            sale.getDiscountType(), sale.getDiscountValue(), sale.getDiscountAmount());
    }
}
