package com.repairmanagement.repairproject.sales;

import jakarta.validation.Valid;
import java.security.Principal;
import java.util.List;
import java.time.LocalDate;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/companies/{companyId}/manual-sales")
public class ManualSaleController {
    private final ManualSaleService service;
    public ManualSaleController(ManualSaleService service) { this.service = service; }

    @GetMapping
    public List<ManualSaleView> history(@PathVariable Long companyId,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to,
            Principal principal) {
        return service.list(companyId, principal.getName(), from, to);
    }

    @GetMapping("/registered-clients")
    public List<RegisteredSaleClientOption> registeredClients(@PathVariable Long companyId,
            @RequestParam String q, Principal principal) {
        return service.searchRegisteredClients(companyId, q, principal.getName());
    }

    @PostMapping("/{saleId}/mark-paid")
    public ManualSaleView markPaid(@PathVariable Long companyId, @PathVariable Long saleId,
            Principal principal) {
        return service.markPaid(companyId, saleId, principal.getName());
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ManualSaleView record(@PathVariable Long companyId,
            @Valid @RequestBody CreateManualSaleRequest request, Principal principal) {
        return service.record(companyId, request, principal.getName());
    }
}
