package com.repairmanagement.repairproject.sales;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

public record CreateManualSaleRequest(
    @NotBlank @Size(max = 150) String customerName,
    @NotNull @Positive Long itemId,
    @NotNull @Positive Integer quantity,
    LocalDate purchaseDate
) {}
