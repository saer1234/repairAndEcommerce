package com.repairmanagement.repairproject.finance;

import java.math.BigDecimal;
import java.math.RoundingMode;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

/** Centralized, server-authoritative discount calculations for repair invoices and manual sales. */
public final class DiscountCalculator {
    private DiscountCalculator() {}
    public static BigDecimal amount(DiscountType requestedType, BigDecimal requestedValue, BigDecimal subtotal) {
        DiscountType type = requestedType == null ? DiscountType.NONE : requestedType;
        BigDecimal value = requestedValue == null ? BigDecimal.ZERO : requestedValue;
        if (subtotal == null || subtotal.signum() < 0 ||
            value.signum() < 0 || value.scale() > 2 || value.precision() - value.scale() > 10) {
            throw bad("Discount must be a non-negative amount with up to two decimal places");
        }
        if (type == DiscountType.NONE) {
            if (value.signum() != 0) throw bad("Choose a discount type when entering a discount");
            return new BigDecimal("0.00");
        }
        if (type == DiscountType.PERCENT && value.compareTo(new BigDecimal("100")) > 0)
            throw bad("Percentage discount must be between 0 and 100");
        BigDecimal discount = (type == DiscountType.PERCENT
            ? subtotal.multiply(value).divide(new BigDecimal("100"), 2, RoundingMode.HALF_UP)
            : value.setScale(2, RoundingMode.HALF_UP));
        if (discount.compareTo(subtotal) > 0) throw bad("Discount cannot exceed the subtotal");
        return discount;
    }
    private static ResponseStatusException bad(String reason) {
        return new ResponseStatusException(HttpStatus.BAD_REQUEST, reason);
    }
}
