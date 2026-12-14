package com.repairmanagement.repairproject.finance;

import com.repairmanagement.repairproject.company.Company;
import com.repairmanagement.repairproject.inventory.InventoryAccess;
import com.repairmanagement.repairproject.order.*;
import com.repairmanagement.repairproject.repair.*;
import com.repairmanagement.repairproject.sales.*;
import com.repairmanagement.repairproject.user.User;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class CompanyRevenueRangeServiceTest {
  @Test void revenueIncludesDeliveryAndCompletedWorkButNotUncompletedOrders() {
    var access=mock(InventoryAccess.class);
    var orders=mock(CustomerOrderRepository.class);
    var items=mock(OrderItemRepository.class);
    var repairs=mock(RepairRequestRepository.class);
    var parts=mock(RepairPartRepository.class);
    var manualSales=mock(ManualSaleRepository.class);
    var invoices=mock(InvoiceRepository.class);
    var shop=new Company("Repair",null,null,null,"USD");
    var customer=new User("Client","a@example.com","hash",null);
    var order=new CustomerOrder(shop,customer,"ORD-A",new BigDecimal("100.00"));
    order.snapshotPrice(new BigDecimal("100.00"),new BigDecimal("10.00"));
    org.springframework.test.util.ReflectionTestUtils.setField(order,"id",5L);
    var item=mock(OrderItem.class);
    when(item.getUnitSellingPrice()).thenReturn(new BigDecimal("50.00"));
    when(item.getUnitCostPrice()).thenReturn(new BigDecimal("20.00"));
    when(item.getQuantity()).thenReturn(2);
    var repair=mock(RepairRequest.class);
    when(repair.getLaborCharge()).thenReturn(new BigDecimal("30.00"));
    when(repair.getLaborCost()).thenReturn(new BigDecimal("12.00"));
    when(repair.getId()).thenReturn(8L);
    when(orders.findByCompany_IdAndStatusAndCompletedAtGreaterThanEqualAndCompletedAtLessThan(
        eq(1L),eq(OrderStatus.COMPLETED),any(),any())).thenReturn(List.of(order));
    when(items.findByOrder_IdOrderByIdAsc(any())).thenReturn(List.of(item));
    when(repairs.findByCompany_IdAndStatusInAndCompletedAtGreaterThanEqualAndCompletedAtLessThan(
        eq(1L),anyList(),any(),any())).thenReturn(List.of(repair));
    var repairPart=mock(RepairPart.class);
    when(repairPart.getUnitSellingPrice()).thenReturn(new BigDecimal("15.00"));
    when(repairPart.getUnitCostPrice()).thenReturn(new BigDecimal("6.00"));
    when(repairPart.getQuantity()).thenReturn(2);
    when(parts.findByRepair_IdOrderByIdAsc(any())).thenReturn(List.of(repairPart));
    when(access.requireActiveCompany(1L)).thenReturn(shop);
    var walkInItem=new com.repairmanagement.repairproject.inventory.Item(shop,"SKU-1","Screen",null,
        new BigDecimal("10.00"),new BigDecimal("40.00"),10);
    var walkIn=new ManualSale(shop,walkInItem,customer,"Walk-in buyer",2,LocalDate.now());
    when(manualSales.findByCompany_IdAndPurchaseDateBetween(eq(1L),any(),any())).thenReturn(List.of(walkIn));
    var service=new CompanyRevenueRangeService(access,orders,items,repairs,parts,manualSales,invoices);
    var result=service.report(1L,LocalDate.now().minusDays(7),LocalDate.now(),"manager@example.com");
    assertEquals(new BigDecimal("180.00"),result.productRevenue());
    assertEquals(new BigDecimal("10.00"),result.deliveryFees());
    assertEquals(new BigDecimal("60.00"),result.repairRevenue());
    assertEquals(new BigDecimal("250.00"),result.totalRevenue());
    assertEquals(new BigDecimal("84.00"),result.directCosts()); // 40 online + 20 walk-in + 12 labor + 12 repair parts
    assertEquals(new BigDecimal("156.00"),result.grossProfit()); // excludes 10 delivery fees
    assertEquals(new BigDecimal("80.00"), result.unconfirmedManualSales());
    assertEquals(BigDecimal.ZERO, result.unpaidManualSales());
    // The same completed repair should contribute less revenue after invoicing with a discount.
    var discountedInvoice=mock(Invoice.class);
    when(discountedInvoice.getStatus()).thenReturn(InvoiceStatus.ISSUED);
    when(discountedInvoice.getDiscountAmount()).thenReturn(new BigDecimal("10.00"));
    when(invoices.findByCompany_IdAndRepair_Id(1L,8L))
        .thenReturn(java.util.Optional.of(discountedInvoice));
    var withDiscount=service.report(1L,LocalDate.now().minusDays(7),LocalDate.now(),"manager@example.com");
    assertEquals(new BigDecimal("50.00"),withDiscount.repairRevenue());
    assertEquals(new BigDecimal("240.00"),withDiscount.totalRevenue());
    assertEquals(new BigDecimal("146.00"),withDiscount.grossProfit());
    verify(access,atLeastOnce()).requireManager(1L,"manager@example.com");
  }
}
