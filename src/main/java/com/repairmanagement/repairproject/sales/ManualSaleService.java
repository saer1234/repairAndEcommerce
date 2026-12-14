package com.repairmanagement.repairproject.sales;

import com.repairmanagement.repairproject.company.Company;
import com.repairmanagement.repairproject.company.CompanyMemberRepository;
import com.repairmanagement.repairproject.inventory.*;
import com.repairmanagement.repairproject.user.User;
import com.repairmanagement.repairproject.user.UserRepository;
import com.repairmanagement.repairproject.user.PlatformRole;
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
    private final UserRepository users;
    private final CompanyMemberRepository memberships;

    public ManualSaleService(ManualSaleRepository sales, ItemRepository items,
                             StockMovementRepository movements, InventoryAccess access,
                             UserRepository users, CompanyMemberRepository memberships) {
        this.sales = sales;
        this.items = items;
        this.movements = movements;
        this.access = access;
        this.users = users;
        this.memberships = memberships;
    }

    /** Search is intentionally bounded and allowed only to the company's owner/manager. */
    @Transactional(readOnly = true)
    public List<RegisteredSaleClientOption> searchRegisteredClients(Long companyId, String search, String email) {
        access.requireManager(companyId, email);
        String term = search == null ? "" : search.trim();
        if (term.length() < 2 || term.length() > 80) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Search needs 2–80 characters");
        }
        return users.findEligibleManualSaleClients(term)
            .stream().map(RegisteredSaleClientOption::of).toList();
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
        if (request == null || request.itemId() == null || request.itemId() <= 0
                || request.quantity() == null || request.quantity() <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Product and positive quantity are required");
        }
        boolean hasTypedName = request.customerName() != null && !request.customerName().isBlank();
        boolean hasAccountId = request.customerUserId() != null;
        // Never trust a submitted name to identify a registered customer.
        if (hasTypedName == hasAccountId ||
            (hasTypedName && request.customerName().trim().length() > 150) ||
            (hasAccountId && request.customerUserId() <= 0)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                "Choose either an unregistered name or a registered customer account");
        }
        User registeredCustomer = null;
        String customerName;
        if (hasAccountId) {
            registeredCustomer = users.findById(request.customerUserId())
                .filter(User::isActive)
                .filter(user -> user.getPlatformRole() == PlatformRole.CLIENT)
                .filter(user -> !memberships.existsByUser_IdAndActiveTrue(user.getId()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Select an active registered customer without company membership"));
            customerName = registeredCustomer.getFullName();
        } else {
            customerName = request.customerName().trim();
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
        // Reject invalid discounts before changing inventory, not after.
        com.repairmanagement.repairproject.finance.DiscountCalculator.amount(
            request.discountType(), request.discountValue(),
            item.getEffectiveSellingPrice().multiply(java.math.BigDecimal.valueOf(request.quantity())));
        item.setStockQuantity(item.getStockQuantity() - request.quantity());
        ManualSale sale = sales.saveAndFlush(new ManualSale(company, item, staff,
            customerName, registeredCustomer, request.quantity(), date,
            request.paymentStatus() == null ? ManualSalePaymentStatus.UNKNOWN : request.paymentStatus(),
            request.discountType(), request.discountValue()));
        movements.save(new StockMovement(item, staff, MovementType.SALE,
            -request.quantity(), "Manual sale #" + sale.getId()));
        return ManualSaleView.of(sale);
    }

    /** Marks a recorded sale fully paid. Does not modify stock or sales revenue twice. */
    @Transactional
    public ManualSaleView markPaid(Long companyId, Long saleId, String email) {
        access.requireManager(companyId, email);
        access.requireActiveCompany(companyId);
        ManualSale sale = sales.lockForPaymentUpdate(companyId, saleId)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Sale not found"));
        if (sale.getPaymentStatus() == ManualSalePaymentStatus.PAID) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Sale is already paid");
        }
        sale.markPaid();
        return ManualSaleView.of(sales.saveAndFlush(sale));
    }
}
