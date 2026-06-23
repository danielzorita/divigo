package com.zorita.divigo.controller;

import com.zorita.divigo.dto.TransferenciaDTO;
import com.zorita.divigo.service.GastoService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/balances")
public class BalanceController {
    private static final Logger logger = LoggerFactory.getLogger(BalanceController.class);

    private final GastoService gastoService;

    public BalanceController(GastoService gastoService) {
        this.gastoService = gastoService;
    }

    @GetMapping("/grupo/{grupoId}")
    public ResponseEntity<List<TransferenciaDTO>> obtenerTransferencias(
            @PathVariable Long grupoId
    ) {
        logger.info("GET /api/balances/grupo/{} - Obteniendo transferencias mínimas", grupoId);
        List<TransferenciaDTO> transferencias = gastoService.calcularTransferenciasMinimas(grupoId);
        return ResponseEntity.ok(transferencias);
    }
}
