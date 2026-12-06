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

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ManualSaleView record(@PathVariable Long companyId,
            @Valid @RequestBody CreateManualSaleRequest request, Principal principal) {
        return service.record(companyId, request, principal.getName());
    }
}
