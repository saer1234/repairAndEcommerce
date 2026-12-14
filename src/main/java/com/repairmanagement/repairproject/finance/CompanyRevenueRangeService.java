package com.repairmanagement.repairproject.finance;
import com.repairmanagement.repairproject.inventory.InventoryAccess;
import com.repairmanagement.repairproject.order.*;
import com.repairmanagement.repairproject.repair.*;
import com.repairmanagement.repairproject.sales.ManualSale;
import com.repairmanagement.repairproject.sales.ManualSaleRepository;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class CompanyRevenueRangeService {
    private final InvoiceRepository invoices;
    private final InventoryAccess access;
    private final ManualSaleRepository manualSales;
    private final CustomerOrderRepository orders;
    private final OrderItemRepository orderItems;
    private final RepairRequestRepository repairs;
    private final RepairPartRepository parts;
    public CompanyRevenueRangeService(InventoryAccess access, CustomerOrderRepository orders,
       OrderItemRepository orderItems, RepairRequestRepository repairs, RepairPartRepository parts,
       ManualSaleRepository manualSales, InvoiceRepository invoices) {
        this.invoices=invoices;
        this.access=access; this.orders=orders; this.orderItems=orderItems; this.repairs=repairs; this.parts=parts;
        this.manualSales=manualSales;
    }
    @Transactional(readOnly=true)
    public CompanyRevenueRangeView report(Long companyId, LocalDate from, LocalDate to, String email) {
        access.requireManager(companyId,email);
        if (from == null || to == null || from.isAfter(to) ||
            from.isBefore(LocalDate.now(java.time.ZoneOffset.UTC).minusYears(5)) ||
            to.isAfter(LocalDate.now(java.time.ZoneOffset.UTC).plusDays(1)) ||
            java.time.temporal.ChronoUnit.DAYS.between(from,to)>366)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Choose a valid date range up to one year");
        var start=from.atStartOfDay(); var end=to.plusDays(1).atStartOfDay();
        var completed=orders.findByCompany_IdAndStatusAndCompletedAtGreaterThanEqualAndCompletedAtLessThan(
            companyId,OrderStatus.COMPLETED,start,end);
        BigDecimal product=BigDecimal.ZERO, delivery=BigDecimal.ZERO, repair=BigDecimal.ZERO;
        BigDecimal productCosts=BigDecimal.ZERO, repairCosts=BigDecimal.ZERO;
        BigDecimal unpaidManualSales=BigDecimal.ZERO, paidManualSales=BigDecimal.ZERO,
            unconfirmedManualSales=BigDecimal.ZERO;
        for (CustomerOrder o:completed) {
            delivery=delivery.add(o.getDeliveryFee());
            for (OrderItem i:orderItems.findByOrder_IdOrderByIdAsc(o.getId())) {
                BigDecimal quantity=BigDecimal.valueOf(i.getQuantity());
                product=product.add(i.getUnitSellingPrice().multiply(quantity));
                productCosts=productCosts.add(i.getUnitCostPrice().multiply(quantity));
            }
        }
        for (ManualSale sale:manualSales.findByCompany_IdAndPurchaseDateBetween(companyId,from,to)) {
            BigDecimal quantity=BigDecimal.valueOf(sale.getQuantity());
            product=product.add(sale.getTotalSellingPrice());
            productCosts=productCosts.add(sale.getUnitCostPrice().multiply(quantity));
            // Classified by sale purchase date, NOT by the date payment was received.
            BigDecimal amount=sale.getTotalSellingPrice();
            switch (sale.getPaymentStatus()) {
                case PAID -> paidManualSales=paidManualSales.add(amount);
                case UNPAID -> unpaidManualSales=unpaidManualSales.add(amount);
                case UNKNOWN -> unconfirmedManualSales=unconfirmedManualSales.add(amount);
            }
        }
        var completedRepairs=repairs.findByCompany_IdAndStatusInAndCompletedAtGreaterThanEqualAndCompletedAtLessThan(
            companyId,List.of(RepairStatus.COMPLETED,RepairStatus.DELIVERED),start,end);
        for (RepairRequest r:completedRepairs) {
            // An invoice's discount is reflected in recognized repair revenue once,
            // using the repair completion date (not the invoice creation date).
            BigDecimal invoiceDiscount = invoices.findByCompany_IdAndRepair_Id(companyId,r.getId())
                .filter(i -> i.getStatus()!=InvoiceStatus.VOID)
                .map(Invoice::getDiscountAmount).orElse(BigDecimal.ZERO);
            repair=repair.add(r.getLaborCharge()).subtract(invoiceDiscount);
            repairCosts=repairCosts.add(r.getLaborCost());
            for (RepairPart part:parts.findByRepair_IdOrderByIdAsc(r.getId())) {
                BigDecimal quantity=BigDecimal.valueOf(part.getQuantity());
                repair=repair.add(part.getUnitSellingPrice().multiply(quantity));
                repairCosts=repairCosts.add(part.getUnitCostPrice().multiply(quantity));
            }
        }
        BigDecimal directCosts=productCosts.add(repairCosts);
        // Gross profit matches the overview definition: exclude delivery fees (delivery costs
        // are not captured), taxes, operating costs, and payment/platform fees.
        BigDecimal grossProfit=product.add(repair).subtract(directCosts);
        return new CompanyRevenueRangeView(from,to,access.requireActiveCompany(companyId).getCurrencyCode(),
            completed.size(),completedRepairs.size(),product,delivery,repair,
            product.add(delivery).add(repair),directCosts,grossProfit,
            paidManualSales,unpaidManualSales,unconfirmedManualSales);
    }
}
