package com.zorita.divigo.controller;

import com.zorita.divigo.dto.CrearGastoDTO;
import com.zorita.divigo.entity.Gasto;
import com.zorita.divigo.service.GastoService;
import jakarta.validation.Valid;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/gastos")
public class GastoController {
    private static final Logger logger = LoggerFactory.getLogger(GastoController.class);

    private final GastoService gastoService;

    public GastoController(GastoService gastoService) {
        this.gastoService = gastoService;
    }

    @PostMapping
    public ResponseEntity<Gasto> crear(@Valid @RequestBody CrearGastoDTO dto) {
        logger.info("POST /api/gastos - Creando gasto para grupo: {}", dto.getGrupoId());
        Gasto gasto = gastoService.crearGasto(dto);
        return ResponseEntity.status(HttpStatus.CREATED).body(gasto);
    }

    @GetMapping("/grupo/{grupoId}")
    public ResponseEntity<List<Gasto>> obtenerPorGrupo(@PathVariable Long grupoId) {
        logger.info("GET /api/gastos/grupo/{} - Obteniendo gastos", grupoId);
        List<Gasto> gastos = gastoService.obtenerPorGrupo(grupoId);
        return ResponseEntity.ok(gastos);
    }

    @GetMapping("/grupo/{grupoId}/paginado")
    public ResponseEntity<Page<Gasto>> obtenerPorGrupoPaginado(
            @PathVariable Long grupoId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        logger.info("GET /api/gastos/grupo/{}/paginado - page: {}, size: {}", grupoId, page, size);
        Pageable pageable = PageRequest.of(page, size);
        Page<Gasto> gastos = gastoService.obtenerPorGrupoPaginado(grupoId, pageable);
        return ResponseEntity.ok(gastos);
    }

    @DeleteMapping("/{gastoId}")
    public ResponseEntity<Void> eliminarGasto(@PathVariable Long gastoId) {
        logger.info("DELETE /api/gastos/{} - Eliminando gasto", gastoId);
        gastoService.eliminarGasto(gastoId);
        return ResponseEntity.noContent().build();
    }
}
