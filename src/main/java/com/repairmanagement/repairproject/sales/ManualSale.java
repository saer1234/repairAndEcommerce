package com.repairmanagement.repairproject.sales;

import com.repairmanagement.repairproject.company.Company;
import com.repairmanagement.repairproject.finance.DiscountCalculator;
import com.repairmanagement.repairproject.finance.DiscountType;
import com.repairmanagement.repairproject.inventory.Item;
import com.repairmanagement.repairproject.user.User;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneOffset;

/** A staff-entered in-person sale; independent of the online order/checkout workflow. */
@Entity
@Table(name = "manual_sales")
public class ManualSale {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "company_id", nullable = false)
    private Company company;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "item_id", nullable = false)
    private Item item;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "recorded_by_user_id", nullable = false)
    private User recordedBy;

    @Column(name = "customer_name", nullable = false, length = 150)
    private String customerName;

    /** Optional registered customer. The name snapshot remains stable if their profile changes. */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_user_id")
    private User customerUser;

    @Column(name = "item_name_snapshot", nullable = false, length = 180)
    private String itemNameSnapshot;

    @Column(name = "item_sku_snapshot", nullable = false, length = 90)
    private String itemSkuSnapshot;

    @Column(name = "quantity", nullable = false)
    private int quantity;

    @Column(name = "unit_selling_price", nullable = false, precision = 12, scale = 2)
    private BigDecimal unitSellingPrice;

    @Enumerated(EnumType.STRING)
    @org.hibernate.annotations.JdbcTypeCode(org.hibernate.type.SqlTypes.VARCHAR)
    @Column(name = "discount_type", nullable = false, length = 12)
    private DiscountType discountType = DiscountType.NONE;

    @Column(name = "discount_value", nullable = false, precision = 12, scale = 2)
    private BigDecimal discountValue = new BigDecimal("0.00");

    @Column(name = "discount_amount", nullable = false, precision = 12, scale = 2)
    private BigDecimal discountAmount = new BigDecimal("0.00");

    @Column(name = "unit_cost_price", nullable = false, precision = 12, scale = 2)
    private BigDecimal unitCostPrice;

    @Column(name = "currency_code", nullable = false, length = 3)
    private String currencyCode;

    @Column(name = "purchase_date", nullable = false)
    private LocalDate purchaseDate;

    @Column(name = "recorded_at", nullable = false)
    private LocalDateTime recordedAt;

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_status", nullable = false, length = 16)
    private ManualSalePaymentStatus paymentStatus = ManualSalePaymentStatus.UNKNOWN;

    @Column(name = "paid_at")
    private LocalDateTime paidAt;

    protected ManualSale() {}

    public ManualSale(Company company, Item item, User recordedBy, String customerName,
                      int quantity, LocalDate purchaseDate) {
        this(company, item, recordedBy, customerName, null, quantity, purchaseDate);
    }

    public ManualSale(Company company, Item item, User recordedBy, String customerName,
                      User customerUser, int quantity, LocalDate purchaseDate) {
        this(company, item, recordedBy, customerName, customerUser, quantity, purchaseDate,
            ManualSalePaymentStatus.UNKNOWN);
    }

    public ManualSale(Company company, Item item, User recordedBy, String customerName,
                      User customerUser, int quantity, LocalDate purchaseDate,
                      ManualSalePaymentStatus paymentStatus) {
        this(company, item, recordedBy, customerName, customerUser, quantity, purchaseDate,
            paymentStatus, null, null);
    }

    public ManualSale(Company company, Item item, User recordedBy, String customerName,
                      User customerUser, int quantity, LocalDate purchaseDate,
                      ManualSalePaymentStatus paymentStatus, DiscountType discountType,
                      BigDecimal discountValue) {
        this.customerUser = customerUser;
        this.paymentStatus = java.util.Objects.requireNonNull(paymentStatus, "paymentStatus");
        if (paymentStatus == ManualSalePaymentStatus.PAID) {
            paidAt = LocalDateTime.now(ZoneOffset.UTC);
        }
        this.company = company;
        this.item = item;
        this.recordedBy = recordedBy;
        this.customerName = customerName;
        this.itemNameSnapshot = item.getName();
        this.itemSkuSnapshot = item.getSku();
        this.quantity = quantity;
        this.unitSellingPrice = item.getEffectiveSellingPrice();
        this.discountType = discountType == null ? DiscountType.NONE : discountType;
        this.discountValue = discountValue == null ? new BigDecimal("0.00") : discountValue;
        this.discountAmount = DiscountCalculator.amount(this.discountType, this.discountValue,
            this.unitSellingPrice.multiply(BigDecimal.valueOf(quantity)));
        this.unitCostPrice = item.getCostPrice();
        this.currencyCode = company.getCurrencyCode();
        this.purchaseDate = purchaseDate;
    }

    @PrePersist
    void onCreate() { recordedAt = LocalDateTime.now(ZoneOffset.UTC); }

    public Long getId() { return id; }
    public Company getCompany() { return company; }
    public Item getItem() { return item; }
    public User getRecordedBy() { return recordedBy; }
    public String getCustomerName() { return customerName; }
    public User getCustomerUser() { return customerUser; }
    public String getItemNameSnapshot() { return itemNameSnapshot; }
    public String getItemSkuSnapshot() { return itemSkuSnapshot; }
    public int getQuantity() { return quantity; }
    public BigDecimal getUnitSellingPrice() { return unitSellingPrice; }
    public DiscountType getDiscountType() { return discountType; }
    public BigDecimal getDiscountValue() { return discountValue; }
    public BigDecimal getDiscountAmount() { return discountAmount; }
    public BigDecimal getSubtotalBeforeDiscount() {
        return unitSellingPrice.multiply(BigDecimal.valueOf(quantity));
    }
    public BigDecimal getTotalSellingPrice() { return getSubtotalBeforeDiscount().subtract(discountAmount); }
    public BigDecimal getUnitCostPrice() { return unitCostPrice; }
    public String getCurrencyCode() { return currencyCode; }
    public LocalDate getPurchaseDate() { return purchaseDate; }
    public LocalDateTime getRecordedAt() { return recordedAt; }
    public ManualSalePaymentStatus getPaymentStatus() { return paymentStatus; }
    public LocalDateTime getPaidAt() { return paidAt; }

    /** One-way settlement: a sale can be collected once, without changing inventory. */
    public void markPaid() {
        if (paymentStatus == ManualSalePaymentStatus.PAID) {
            throw new IllegalStateException("Sale is already marked paid");
        }
        paymentStatus = ManualSalePaymentStatus.PAID;
        paidAt = LocalDateTime.now(ZoneOffset.UTC);
    }
}
