package com.repairmanagement.repairproject.sales;

import com.repairmanagement.repairproject.company.Company;
import com.repairmanagement.repairproject.inventory.*;
import com.repairmanagement.repairproject.user.User;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.web.server.ResponseStatusException;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class ManualSaleServiceTest {
    ManualSaleRepository sales = mock(ManualSaleRepository.class);
    ItemRepository items = mock(ItemRepository.class);
    StockMovementRepository movements = mock(StockMovementRepository.class);
    InventoryAccess access = mock(InventoryAccess.class);
    ManualSaleService service = new ManualSaleService(sales, items, movements, access);
    Company company;
    Item item;
    User manager;

    @BeforeEach void init() {
        company = new Company("Wolf Tech Repair", null, null, null, "USD");
        ReflectionTestUtils.setField(company, "id", 12L);
        item = new Item(company, "SCREEN-01", "Phone screen", null,
            new BigDecimal("25.00"), new BigDecimal("60.00"), 5);
        ReflectionTestUtils.setField(item, "id", 33L);
        manager = new User("Manager", "manager@example.com", "hash", null);
        ReflectionTestUtils.setField(manager, "id", 3L);
        when(access.requireManager(12L, "manager@example.com")).thenReturn(manager);
        when(access.requireActiveCompany(12L)).thenReturn(company);
        when(items.lockForUpdate(12L, 33L)).thenReturn(Optional.of(item));
        when(sales.saveAndFlush(any(ManualSale.class))).thenAnswer(inv -> {
            ManualSale sale = inv.getArgument(0);
            ReflectionTestUtils.setField(sale, "id", 91L);
            ReflectionTestUtils.setField(sale, "recordedAt", java.time.LocalDateTime.now(ZoneOffset.UTC));
            return sale;
        });
    }

    @Test void recordsSaleDeductsStockAndAudits() {
        ManualSaleView view = service.record(12L,
            new CreateManualSaleRequest("  Sarah Client ", 33L, 2, LocalDate.of(2026, 11, 10)),
            "manager@example.com");
        assertEquals(3, item.getStockQuantity());
        assertEquals("Sarah Client", view.customerName());
        assertEquals(2, view.quantity());
        assertEquals(new BigDecimal("120.00"), view.totalSellingPrice());
        assertEquals(new BigDecimal("50.00"), view.totalCostPrice());
        assertEquals(new BigDecimal("70.00"), view.grossProfit());
        assertEquals(LocalDate.of(2026, 11, 10), view.purchaseDate());
        verify(movements).save(argThat(m -> m.getMovementType() == MovementType.SALE
            && m.getQuantityChange() == -2 && m.getNote().equals("Manual sale #91")));
    }

    @Test void dateDefaultsToUtcToday() {
        var view = service.record(12L, new CreateManualSaleRequest("Client", 33L, 1, null), "manager@example.com");
        assertEquals(LocalDate.now(ZoneOffset.UTC), view.purchaseDate());
    }

    @Test void failsAtomicallyWhenStockInsufficient() {
        var err = assertThrows(ResponseStatusException.class, () -> service.record(12L,
            new CreateManualSaleRequest("Client", 33L, 6, null), "manager@example.com"));
        assertEquals(HttpStatus.CONFLICT, err.getStatusCode());
        assertEquals(5, item.getStockQuantity());
        verify(sales, never()).saveAndFlush(any());
        verify(movements, never()).save(any());
    }

    @Test void historyUsesServerSideDateRangeAndEnforcesManagerRole() {
        LocalDate from = LocalDate.now(ZoneOffset.UTC).minusDays(10);
        LocalDate to = LocalDate.now(ZoneOffset.UTC);
        when(sales.findByCompany_IdAndPurchaseDateBetweenOrderByPurchaseDateDescIdDesc(12L, from, to))
            .thenReturn(java.util.List.of());
        assertTrue(service.list(12L, "manager@example.com", from, to).isEmpty());
        verify(sales).findByCompany_IdAndPurchaseDateBetweenOrderByPurchaseDateDescIdDesc(12L, from, to);
        assertEquals(HttpStatus.BAD_REQUEST, assertThrows(ResponseStatusException.class, () ->
            service.list(12L, "manager@example.com", from, null)).getStatusCode());
        assertEquals(HttpStatus.BAD_REQUEST, assertThrows(ResponseStatusException.class, () ->
            service.list(12L, "manager@example.com", to, from)).getStatusCode());
        assertEquals(HttpStatus.BAD_REQUEST, assertThrows(ResponseStatusException.class, () ->
            service.list(12L, "manager@example.com", from.minusYears(2), to)).getStatusCode());
        assertEquals(HttpStatus.BAD_REQUEST, assertThrows(ResponseStatusException.class, () ->
            service.list(12L, "manager@example.com", from, to.plusDays(2))).getStatusCode());
    }

    @Test void blocksUnauthorizedStaff() {
        when(access.requireManager(12L, "employee@example.com"))
            .thenThrow(new ResponseStatusException(HttpStatus.FORBIDDEN));
        assertThrows(ResponseStatusException.class, () -> service.record(12L,
            new CreateManualSaleRequest("Client", 33L, 1, null), "employee@example.com"));
        assertThrows(ResponseStatusException.class, () -> service.list(12L, "employee@example.com"));
        verify(items, never()).lockForUpdate(any(), any());
    }

    @Test void blocksZeroQuantityAndFutureDate() {
        assertEquals(HttpStatus.BAD_REQUEST, assertThrows(ResponseStatusException.class, () -> service.record(12L,
            new CreateManualSaleRequest("Client", 33L, 0, null), "manager@example.com")).getStatusCode());
        assertEquals(HttpStatus.BAD_REQUEST, assertThrows(ResponseStatusException.class, () -> service.record(12L,
            new CreateManualSaleRequest("Client", 33L, 1, LocalDate.now(ZoneOffset.UTC).plusDays(1)),
            "manager@example.com")).getStatusCode());
        verify(sales, never()).saveAndFlush(any());
    }
}
