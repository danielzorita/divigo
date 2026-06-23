package com.zorita.divigo.controller;

import com.zorita.divigo.entity.Grupo;
import com.zorita.divigo.service.GrupoService;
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
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/grupos")
public class GrupoController {
    private static final Logger logger = LoggerFactory.getLogger(GrupoController.class);
    private final GrupoService grupoService;
    private final com.zorita.divigo.service.GastoService gastoService;
    private final com.zorita.divigo.repository.UsuarioRepository usuarioRepository;

    public GrupoController(GrupoService grupoService, com.zorita.divigo.service.GastoService gastoService, com.zorita.divigo.repository.UsuarioRepository usuarioRepository) {
        this.grupoService = grupoService;
        this.gastoService = gastoService;
        this.usuarioRepository = usuarioRepository;
    }

    @PostMapping
    public ResponseEntity<com.zorita.divigo.dto.GrupoDTO> crearGrupo(
            @Valid @RequestBody Grupo grupo, 
            org.springframework.security.core.Authentication authentication) {
        logger.info("POST /api/grupos - Creando grupo: {}", grupo.getNombre());
        Grupo grupoCreado = grupoService.guardar(grupo, authentication.getName());
        return ResponseEntity.status(HttpStatus.CREATED).body(com.zorita.divigo.dto.GrupoDTO.fromEntity(grupoCreado));
    }

    @GetMapping
    public ResponseEntity<List<com.zorita.divigo.dto.GrupoDTO>> obtenerGrupos(
            org.springframework.security.core.Authentication authentication) {
        String email = authentication.getName();
        logger.info("GET /api/grupos - Obteniendo grupos para el usuario: {}", email);
        List<Grupo> grupos = grupoService.obtenerPorUsuario(email);
        List<com.zorita.divigo.dto.GrupoDTO> gruposDTO = grupos.stream()
                .map(com.zorita.divigo.dto.GrupoDTO::fromEntity)
                .collect(java.util.stream.Collectors.toList());
        return ResponseEntity.ok(gruposDTO);
    }

    @GetMapping("/paginado")
    public ResponseEntity<Page<com.zorita.divigo.dto.GrupoDTO>> obtenerGruposPaginado(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        logger.info("GET /api/grupos/paginado - page: {}, size: {}", page, size);
        Pageable pageable = PageRequest.of(page, size);
        Page<Grupo> grupos = grupoService.obtenerTodos(pageable);
        return ResponseEntity.ok(grupos.map(com.zorita.divigo.dto.GrupoDTO::fromEntity));
    }
    @GetMapping("/{grupoId}")
    public ResponseEntity<com.zorita.divigo.dto.GrupoDTO> obtenerGrupo(@PathVariable Long grupoId) {
        logger.info("GET /api/grupos/{} - Obteniendo grupo", grupoId);
        Grupo grupo = grupoService.obtenerPorId(grupoId);
        return ResponseEntity.ok(com.zorita.divigo.dto.GrupoDTO.fromEntity(grupo));
    }

    @GetMapping("/{grupoId}/detalles")
    public ResponseEntity<com.zorita.divigo.dto.GrupoDetalleDTO> obtenerDetallesGrupo(
            @PathVariable Long grupoId,
            org.springframework.security.core.Authentication authentication) {
        logger.info("GET /api/grupos/{}/detalles - Obteniendo detalles", grupoId);
        
        com.zorita.divigo.entity.Usuario currentUser = usuarioRepository.findByEmail(authentication.getName()).orElseThrow();
        Grupo grupo = grupoService.obtenerPorId(grupoId);
        
        List<com.zorita.divigo.dto.UsuarioDTO> participantes = grupo.getUsuarios().stream()
                .map(com.zorita.divigo.dto.UsuarioDTO::fromEntity)
                .collect(Collectors.toList());
                
        List<com.zorita.divigo.dto.MovimientoDTO> movimientos = gastoService.obtenerPorGrupo(grupoId).stream()
                .map(g -> new com.zorita.divigo.dto.MovimientoDTO(
                        g.getId(),
                        g.getDescripcion(),
                        g.getMonto(),
                        g.getPagadoPor().getId().equals(currentUser.getId()),
                        g.getCategoria() != null ? g.getCategoria() : "Otros",
                        g.getFecha()
                )).collect(Collectors.toList());
                
        List<com.zorita.divigo.dto.TransferenciaDTO> transferencias = gastoService.calcularTransferenciasMinimas(grupoId);

        return ResponseEntity.ok(new com.zorita.divigo.dto.GrupoDetalleDTO(
                grupo.getId(),
                grupo.getNombre(),
                participantes,
                movimientos,
                transferencias
        ));
    }

    @PostMapping("/{grupoId}/usuarios/{usuarioId}")
    public ResponseEntity<com.zorita.divigo.dto.GrupoDTO> agregarUsuario(
            @PathVariable Long grupoId,
            @PathVariable Long usuarioId
    ) {
        logger.info("POST /api/grupos/{}/usuarios/{} - Agregando usuario", grupoId, usuarioId);
        Grupo grupo = grupoService.agregarUsuario(grupoId, usuarioId);
        return ResponseEntity.ok(com.zorita.divigo.dto.GrupoDTO.fromEntity(grupo));
    }

    @DeleteMapping("/{grupoId}/usuarios/{usuarioId}")
    public ResponseEntity<com.zorita.divigo.dto.GrupoDTO> removerUsuario(
            @PathVariable Long grupoId,
            @PathVariable Long usuarioId
    ) {
        logger.info("DELETE /api/grupos/{}/usuarios/{} - Removiendo usuario", grupoId, usuarioId);
        Grupo grupo = grupoService.removerUsuario(grupoId, usuarioId);
        return ResponseEntity.ok(com.zorita.divigo.dto.GrupoDTO.fromEntity(grupo));
    }
}
