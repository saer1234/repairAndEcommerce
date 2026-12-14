import { DecimalPipe } from '@angular/common';
import { HttpErrorResponse } from '@angular/common/http';
import { Component, effect, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { Api } from '../../api';
import { CompanyContext } from '../../core/services/company-context';
import { StoreLanguageService } from '../../core/services/store-language.service';

interface SaleProduct {
  id: number;
  name: string;
  sku: string;
  active: boolean;
  stockQuantity: number;
  effectivePrice: number;
  costPrice: number;
  currencyCode: string;
}

interface RegisteredCustomer {
  id: number;
  fullName: string;
  email: string;
}

interface ManualSale {
  id: number;
  itemId: number;
  customerName: string;
  customerUserId: number | null;
  itemName: string;
  itemSku: string;
  quantity: number;
  purchaseDate: string;
  unitSellingPrice: number;
  totalSellingPrice: number;
  unitCostPrice: number;
  totalCostPrice: number;
  grossProfit: number;
  subtotalBeforeDiscount: number;
  discountType: 'NONE' | 'PERCENT' | 'FIXED';
  discountValue: number;
  discountAmount: number;
  currencyCode: string;
  recordedAt: string;
  paymentStatus: 'PAID' | 'UNPAID' | 'UNKNOWN';
  paidAt: string | null;
}

@Component({
  selector: 'app-manual-sales-page',
  imports: [FormsModule, DecimalPipe, RouterLink],
  templateUrl: './manual-sales.page.html',
  styleUrl: './manual-sales.page.css',
})
export class ManualSalesPage {
  readonly ctx = inject(CompanyContext);
  readonly lang = inject(StoreLanguageService);
  private readonly api = inject(Api);
  readonly products = signal<SaleProduct[]>([]);
  readonly history = signal<ManualSale[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly error = signal('');
  readonly success = signal('');

  customerName = '';
  customerMode: 'unregistered' | 'registered' = 'unregistered';
  registeredSearch = '';
  selectedCustomerUserId: number | null = null;
  readonly registeredResults = signal<RegisteredCustomer[]>([]);
  readonly registeredLoading = signal(false);
  readonly registeredSearchError = signal('');
  private registeredRequest = 0;
  private customerSelectionCompanyId: number | null = null;
  selectedItemId: number | null = null;
  quantity: number | null = 1;
  purchaseDate = ''; // Blank = the backend's current UTC date.
  paymentStatus: '' | 'PAID' | 'UNPAID' = ''; // Require explicit confirmation.
  discountType: 'NONE' | 'PERCENT' | 'FIXED' = 'NONE';
  discountValue: number = 0;
  readonly settlingId = signal<number | null>(null);
  search = '';
  // Date inputs use ISO UTC dates, matching the backend's purchase-date convention.
  private readonly today = new Date().toISOString().slice(0, 10);
  dateFrom = '';
  dateTo = '';
  readonly dateError = signal('');
  readonly dateLoading = signal(false);
  private historyRequest = 0;
  private historyCompanyId: number | null = null;
  private appliedFrom = this.dateFrom;
  private appliedTo = this.dateTo;

  constructor() {
    effect(() => {
      const companyId = this.ctx.managedSelected();
      const permitted = this.ctx.canManage();
      if (this.customerSelectionCompanyId !== companyId) {
        this.customerSelectionCompanyId = companyId;
        this.customerName = '';
        this.clearCustomerSearch();
      }
      if (companyId && permitted) this.load(companyId);
      else {
        this.products.set([]); this.history.set([]); this.selectedItemId = null;
        ++this.historyRequest; this.historyCompanyId = null;
        this.clearCustomerSearch();
      }
    });
  }

  private base(companyId: number): string { return `/companies/${companyId}`; }
  chosenProduct(): SaleProduct | undefined {
    return this.products().find(p => p.id === this.selectedItemId);
  }
  availableProducts(): SaleProduct[] {
    return this.products().filter(p => p.active && p.stockQuantity > 0);
  }
  onCustomerModeChange(): void {
    this.customerName = '';
    this.clearCustomerSearch();
    this.error.set('');
  }
  clearCustomerSearch(): void {
    ++this.registeredRequest;
    this.registeredResults.set([]);
    this.registeredLoading.set(false);
    this.registeredSearchError.set('');
    this.registeredSearch = '';
    this.selectedCustomerUserId = null;
  }
  onRegisteredSearchChanged(): void {
    ++this.registeredRequest;
    this.selectedCustomerUserId = null;
    this.registeredResults.set([]);
    this.registeredLoading.set(false);
    this.registeredSearchError.set('');
  }
  selectedRegisteredCustomer(): RegisteredCustomer | undefined {
    return this.registeredResults().find(c => c.id === this.selectedCustomerUserId);
  }
  searchRegisteredCustomers(): void {
    const companyId = this.ctx.managedSelected();
    const q = this.registeredSearch.trim();
    if (this.customerMode !== 'registered' || !companyId || !this.ctx.canManage() ||
        q.length < 2 || q.length > 80) return;
    const request = ++this.registeredRequest;
    this.registeredSearchError.set('');
    this.selectedCustomerUserId = null;
    this.registeredResults.set([]);
    this.registeredLoading.set(true);
    this.api.get<RegisteredCustomer[]>(`${this.base(companyId)}/manual-sales/registered-clients?q=${encodeURIComponent(q)}`).subscribe({
      next: clients => {
        if (request !== this.registeredRequest || this.ctx.managedSelected() !== companyId ||
            this.customerMode !== 'registered' || this.registeredSearch.trim() !== q) return;
        this.registeredResults.set(clients);
        this.registeredLoading.set(false);
      },
      error: () => {
        if (request !== this.registeredRequest || this.ctx.managedSelected() !== companyId ||
            this.customerMode !== 'registered') return;
        this.registeredLoading.set(false);
        this.registeredSearchError.set(this.lang.t('Could not search registered customers.'));
      }
    });
  }
  canSubmit(): boolean {
    const product = this.chosenProduct();
    return this.ctx.canManage() && !!product?.active &&
      (this.customerMode === 'unregistered'
        ? !!this.customerName.trim() && this.customerName.trim().length <= 150
        : this.selectedCustomerUserId != null && !!this.selectedRegisteredCustomer()) &&
      typeof this.quantity === 'number' && Number.isInteger(this.quantity) &&
      this.quantity > 0 && this.quantity <= product.stockQuantity && this.validDiscount() &&
      (this.paymentStatus === 'PAID' || this.paymentStatus === 'UNPAID') && !this.saving();
  }
  saleSubtotal(): number {
    const product = this.chosenProduct();
    return product && this.quantity && this.quantity > 0 ? Math.round(product.effectivePrice * this.quantity * 100) / 100 : 0;
  }
  saleDiscount(): number {
    const subtotal = this.saleSubtotal();
    const value = Number(this.discountValue);
    if (!Number.isFinite(value) || value < 0) return 0;
    return this.discountType === 'PERCENT'
      ? Math.round((subtotal * value / 100 + Number.EPSILON) * 100) / 100
      : this.discountType === 'FIXED' ? value : 0;
  }
  validDiscount(): boolean {
    const value = Number(this.discountValue);
    return Number.isFinite(value) && value >= 0 && Math.abs(Math.round(value * 100) - value * 100) < 1e-7 &&
      (this.discountType !== 'NONE' || value === 0) &&
      (this.discountType !== 'PERCENT' || value <= 100) &&
      this.saleDiscount() <= this.saleSubtotal();
  }
  saleTotal(): number { return Math.round((this.saleSubtotal() - this.saleDiscount()) * 100) / 100; }
  saleCost(): number {
    const product = this.chosenProduct();
    return product && this.quantity && this.quantity > 0 ? product.costPrice * this.quantity : 0;
  }
  saleProfit(): number { return Math.round((this.saleTotal() - this.saleCost()) * 100) / 100; }
  applyDateRange(): void {
    this.dateError.set('');
    if ((!!this.dateFrom) !== (!!this.dateTo) ||
        (this.dateFrom && (this.dateFrom > this.dateTo || this.dateTo > this.today ||
          (Date.parse(this.dateTo) - Date.parse(this.dateFrom)) / 86400000 > 366))) {
      this.dateError.set(this.lang.t('Select both dates, up to one year, ending no later than today.'));
      return;
    }
    this.appliedFrom = this.dateFrom;
    this.appliedTo = this.dateTo;
    const companyId = this.ctx.managedSelected();
    if (companyId) this.loadHistory(companyId);
  }
  showAllDates(): void {
    this.dateFrom = '';
    this.dateTo = '';
    this.applyDateRange();
  }
  filteredHistory(): ManualSale[] {
    const query = this.search.trim().toLocaleLowerCase();
    return query ? this.history().filter(s =>
      [s.customerName, s.itemName, s.itemSku, String(s.id)]
        .some(field => field.toLocaleLowerCase().includes(query))) : this.history();
  }
  recordedUnits(): number { return this.history().reduce((sum, s) => sum + s.quantity, 0); }
  recordedTotal(): number { return this.history().reduce((sum, s) => sum + s.totalSellingPrice, 0); }
  recordedCosts(): number { return this.history().reduce((sum, s) => sum + s.totalCostPrice, 0); }
  recordedProfit(): number { return this.history().reduce((sum, s) => sum + s.grossProfit, 0); }
  paidSaleValue(): number { return this.history().filter(s => s.paymentStatus === 'PAID').reduce((sum,s) => sum+s.totalSellingPrice,0); }
  unpaidSaleValue(): number { return this.history().filter(s => s.paymentStatus === 'UNPAID').reduce((sum,s) => sum+s.totalSellingPrice,0); }
  unknownSaleValue(): number { return this.history().filter(s => s.paymentStatus === 'UNKNOWN').reduce((sum,s) => sum+s.totalSellingPrice,0); }
  currency(): string { return this.ctx.managedCompany()?.currencyCode || ''; }

  load(companyId = this.ctx.managedSelected()): void {
    if (!companyId || !this.ctx.canManage()) return;
    this.loading.set(true);
    this.error.set('');
    this.api.get<SaleProduct[]>(`${this.base(companyId)}/inventory/items`).subscribe({
      next: data => {
        if (this.ctx.managedSelected() !== companyId) return;
        this.products.set(data);
        if (!data.some(p => p.id === this.selectedItemId && p.active && p.stockQuantity > 0)) {
          this.selectedItemId = null;
        }
        this.loading.set(false);
      },
      error: e => {
        if (this.ctx.managedSelected() !== companyId) return;
        this.loading.set(false);
        this.error.set(this.explain(e, 'Could not load company products.'));
      }
    });
    this.loadHistory(companyId);
  }

  private loadHistory(companyId: number): void {
    const request = ++this.historyRequest;
    if (this.historyCompanyId !== companyId) {
      this.history.set([]);
      this.historyCompanyId = companyId;
    }
    this.dateError.set('');
    const query = this.appliedFrom && this.appliedTo
      ? `?from=${encodeURIComponent(this.appliedFrom)}&to=${encodeURIComponent(this.appliedTo)}` : '';
    this.dateLoading.set(true);
    this.api.get<ManualSale[]>(`${this.base(companyId)}/manual-sales${query}`).subscribe({
      next: data => {
        if (this.ctx.managedSelected() !== companyId || request !== this.historyRequest) return;
        this.history.set(data);
        this.dateLoading.set(false);
      },
      error: e => {
        if (this.ctx.managedSelected() !== companyId || request !== this.historyRequest) return;
        this.dateLoading.set(false);
        this.dateError.set(this.explain(e, 'Could not load sales history.'));
      }
    });
  }

  recordSale(): void {
    const companyId = this.ctx.managedSelected();
    if (!companyId || !this.canSubmit()) return;
    this.saving.set(true);
    this.error.set(''); this.success.set('');
    this.api.post<ManualSale>(`${this.base(companyId)}/manual-sales`, {
      customerName: this.customerMode === 'unregistered' ? this.customerName.trim() : null,
      customerUserId: this.customerMode === 'registered' ? this.selectedCustomerUserId : null,
      itemId: this.selectedItemId,
      quantity: this.quantity,
      purchaseDate: this.purchaseDate || null,
      paymentStatus: this.paymentStatus,
      discountType: this.discountType,
      discountValue: this.discountType === 'NONE' ? 0 : this.discountValue
    }).subscribe({
      next: result => {
        this.saving.set(false);
        if (this.ctx.managedSelected() !== companyId) return;
        this.success.set(`${this.lang.t('Sale recorded successfully')} #${result.id}`);
        this.customerName = '';
        this.clearCustomerSearch();
        this.quantity = 1;
        this.purchaseDate = '';
        this.paymentStatus = '';
        this.discountType = 'NONE'; this.discountValue = 0;
        this.loadHistory(companyId); // Keep metrics and history consistent with the applied range.
        this.loadProducts(companyId);
      },
      error: e => {
        this.saving.set(false);
        this.error.set(this.explain(e, 'Could not record this sale.'));
        if ((e as HttpErrorResponse)?.status === 409) this.loadProducts(companyId);
      }
    });
  }

  markPaid(sale: ManualSale): void {
    const companyId = this.ctx.managedSelected();
    if (!companyId || !this.ctx.canManage() || sale.paymentStatus === 'PAID' || this.settlingId() !== null) return;
    this.settlingId.set(sale.id);
    this.error.set(''); this.success.set('');
    this.api.post<ManualSale>(`${this.base(companyId)}/manual-sales/${sale.id}/mark-paid`, {}).subscribe({
      next: updated => {
        this.settlingId.set(null);
        if (this.ctx.managedSelected() !== companyId) return;
        this.history.update(rows => rows.map(row => row.id === updated.id ? updated : row));
        this.success.set(this.lang.t('Payment recorded successfully.'));
      },
      error: e => {
        this.settlingId.set(null);
        if (this.ctx.managedSelected() !== companyId) return;
        this.error.set((e as HttpErrorResponse)?.status === 409
          ? this.lang.t('This sale is already marked paid.')
          : this.lang.t('Could not update payment status.'));
        this.loadHistory(companyId);
      }
    });
  }

  private loadProducts(companyId: number): void {
    this.api.get<SaleProduct[]>(`${this.base(companyId)}/inventory/items`).subscribe({
      next: data => {
        if (this.ctx.managedSelected() !== companyId) return;
        this.products.set(data);
        if (!data.some(p => p.id === this.selectedItemId && p.active && p.stockQuantity > 0)) this.selectedItemId = null;
      }
    });
  }

  private explain(raw: unknown, fallback: string): string {
    const error = raw as HttpErrorResponse;
    if (error?.status === 409) return this.lang.t('Insufficient stock or product unavailable. Refresh and try again.');
    if (error?.status === 403 || error?.status === 404) return this.lang.t('Only this company owner or manager can record sales.');
    if (error?.status === 400) return this.lang.t('Check the customer, product, quantity, date, and discount.');
    return this.lang.t(fallback);
  }
}
