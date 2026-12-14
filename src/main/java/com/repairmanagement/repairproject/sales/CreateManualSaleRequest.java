package com.repairmanagement.repairproject.sales;

import com.repairmanagement.repairproject.finance.DiscountType;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

/** Exactly one of customerName (unregistered) or customerUserId (registered) is required. */
public record CreateManualSaleRequest(
    @Size(max = 150) String customerName,
    @Positive Long customerUserId,
    @NotNull @Positive Long itemId,
    @NotNull @Positive Integer quantity,
    LocalDate purchaseDate,
    ManualSalePaymentStatus paymentStatus,
    DiscountType discountType,
    java.math.BigDecimal discountValue
) {
    /** Retains the original four-argument constructor for existing Java callers/tests. */
    public CreateManualSaleRequest(String customerName, Long itemId, Integer quantity, LocalDate purchaseDate) {
        this(customerName, null, itemId, quantity, purchaseDate, ManualSalePaymentStatus.UNKNOWN, null, null);
    }

    /** Compatibility with the V33 five-argument API. Legacy callers have unknown payment status. */
    public CreateManualSaleRequest(String customerName, Long customerUserId, Long itemId,
                                   Integer quantity, LocalDate purchaseDate) {
        this(customerName, customerUserId, itemId, quantity, purchaseDate,
            ManualSalePaymentStatus.UNKNOWN, null, null);
    }

    /** Preserve V34 calls with payment status but no discount. */
    public CreateManualSaleRequest(String customerName, Long customerUserId, Long itemId,
                                   Integer quantity, LocalDate purchaseDate, ManualSalePaymentStatus paymentStatus) {
        this(customerName, customerUserId, itemId, quantity, purchaseDate, paymentStatus, null, null);
    }
}
