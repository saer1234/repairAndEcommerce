package com.repairmanagement.repairproject.sales;

import com.repairmanagement.repairproject.company.Company;
import com.repairmanagement.repairproject.inventory.*;
import com.repairmanagement.repairproject.user.User;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ManualSaleService {
    private final ManualSaleRepository sales;
    private final ItemRepository items;
    private final StockMovementRepository movements;
    private final InventoryAccess access;

    public ManualSaleService(ManualSaleRepository sales, ItemRepository items,
                             StockMovementRepository movements, InventoryAccess access) {
        this.sales = sales;
        this.items = items;
        this.movements = movements;
        this.access = access;
    }

    @Transactional(readOnly = true)
    public List<ManualSaleView> list(Long companyId, String email) {
        return list(companyId, email, null, null);
    }

    @Transactional(readOnly = true)
    public List<ManualSaleView> list(Long companyId, String email, LocalDate from, LocalDate to) {
        access.requireManager(companyId, email);
        if ((from == null) != (to == null)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Both from and to dates are required");
        }
        if (from != null && (from.isAfter(to)
                || java.time.temporal.ChronoUnit.DAYS.between(from, to) > 366
                || to.isAfter(LocalDate.now(ZoneOffset.UTC)))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Choose a valid date range up to one year");
        }
        List<ManualSale> selected = from == null
            ? sales.findByCompany_IdOrderByPurchaseDateDescIdDesc(companyId)
            : sales.findByCompany_IdAndPurchaseDateBetweenOrderByPurchaseDateDescIdDesc(companyId, from, to);
        return selected.stream().map(ManualSaleView::of).toList();
    }

    @Transactional
    public ManualSaleView record(Long companyId, CreateManualSaleRequest request, String email) {
        // Live company-role authorization; client and employee accounts cannot enter sales.
        User staff = access.requireManager(companyId, email);
        Company company = access.requireActiveCompany(companyId);
        if (request == null || request.customerName() == null || request.customerName().isBlank()
                || request.customerName().trim().length() > 150 || request.itemId() == null
                || request.itemId() <= 0 || request.quantity() == null || request.quantity() <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Customer, product and positive quantity are required");
        }
        LocalDate date = request.purchaseDate() == null ? LocalDate.now(ZoneOffset.UTC) : request.purchaseDate();
        if (date.isAfter(LocalDate.now(ZoneOffset.UTC))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Purchase date cannot be in the future");
        }
        // Same pessimistic lock as online checkout and repair stock usage.
        Item item = items.lockForUpdate(companyId, request.itemId())
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found"));
        if (!item.isActive()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Product is archived");
        }
        if (item.getStockQuantity() < request.quantity()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Not enough stock for this sale");
        }
        item.setStockQuantity(item.getStockQuantity() - request.quantity());
        ManualSale sale = sales.saveAndFlush(new ManualSale(company, item, staff,
            request.customerName().trim(), request.quantity(), date));
        movements.save(new StockMovement(item, staff, MovementType.SALE,
            -request.quantity(), "Manual sale #" + sale.getId()));
        return ManualSaleView.of(sale);
    }
}
