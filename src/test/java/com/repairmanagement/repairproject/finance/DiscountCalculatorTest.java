package com.repairmanagement.repairproject.finance;

import java.math.BigDecimal;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;
import static org.junit.jupiter.api.Assertions.*;

class DiscountCalculatorTest {
    @Test void percentRoundsHalfUp() {
        assertEquals(new BigDecimal("1.01"), DiscountCalculator.amount(DiscountType.PERCENT,
            new BigDecimal("10.00"),new BigDecimal("10.05")));
    }
    @Test void fixedAmount() {
        assertEquals(new BigDecimal("12.50"), DiscountCalculator.amount(DiscountType.FIXED,
            new BigDecimal("12.50"),new BigDecimal("100.00")));
    }
    @Test void rejectsOverDiscountAndPercentAbove100() {
        assertThrows(ResponseStatusException.class,()->DiscountCalculator.amount(
            DiscountType.FIXED,new BigDecimal("101"),new BigDecimal("100.00")));
        assertThrows(ResponseStatusException.class,()->DiscountCalculator.amount(
            DiscountType.PERCENT,new BigDecimal("101"),new BigDecimal("100.00")));
    }
    @Test void zeroDiscountKeepsOldBehavior() {
        assertEquals(new BigDecimal("0.00"),DiscountCalculator.amount(null,null,new BigDecimal("30.00")));
    }
}
