package com.zorita.divigo.controller;

import com.zorita.divigo.entity.Usuario;
import com.zorita.divigo.service.UsuarioService;
import jakarta.validation.Valid;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

@RestController
@RequestMapping("/api/usuarios")
public class UsuarioController {
    private static final Logger logger = LoggerFactory.getLogger(UsuarioController.class);

    private final UsuarioService usuarioService;

    public UsuarioController(UsuarioService usuarioService) {
        this.usuarioService = usuarioService;
    }

    @GetMapping("/{id}")
    public ResponseEntity<Usuario> obtenerUsuario(@PathVariable Long id) {
        logger.info("GET /api/usuarios/{} - Obteniendo usuario", id);
        Usuario usuario = usuarioService.obtenerPorId(id);
        return ResponseEntity.ok(usuario);
    }

    @GetMapping
    public ResponseEntity<Page<Usuario>> obtenerUsuarios(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        logger.info("GET /api/usuarios - page: {}, size: {}", page, size);
        Pageable pageable = PageRequest.of(page, size);
        Page<Usuario> usuarios = usuarioService.obtenerTodos(pageable);
        return ResponseEntity.ok(usuarios);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Usuario> actualizarUsuario(
            @PathVariable Long id,
            @Valid @RequestBody com.zorita.divigo.dto.ActualizarUsuarioDTO dto) {
        logger.info("PUT /api/usuarios/{} - Actualizando usuario", id);
        Usuario usuarioActualizado = usuarioService.actualizarUsuario(id, dto);
        return ResponseEntity.ok(usuarioActualizado);
    }

    @GetMapping("/{id}/dashboard")
    public ResponseEntity<com.zorita.divigo.dto.DashboardDTO> obtenerDashboard(@PathVariable Long id) {
        logger.info("GET /api/usuarios/{}/dashboard - Obteniendo balance global", id);
        com.zorita.divigo.dto.DashboardDTO dashboard = usuarioService.obtenerDashboard(id);
        return ResponseEntity.ok(dashboard);
    }

    @GetMapping("/{id}/deudas")
    public ResponseEntity<com.zorita.divigo.dto.DeudasResumenDTO> obtenerDeudas(@PathVariable Long id) {
        logger.info("GET /api/usuarios/{}/deudas - Obteniendo deudas", id);
        com.zorita.divigo.dto.DeudasResumenDTO deudas = usuarioService.obtenerDeudas(id);
        return ResponseEntity.ok(deudas);
    }

    @PostMapping("/{id}/avatar")
    public ResponseEntity<Usuario> subirAvatar(@PathVariable Long id, @RequestParam("file") MultipartFile file) {
        try {
            logger.info("POST /api/usuarios/{}/avatar - Subiendo avatar", id);
            Usuario usuario = usuarioService.obtenerPorId(id);

            String uploadDir = "uploads/";
            Path uploadPath = Paths.get(uploadDir);
            if (!Files.exists(uploadPath)) {
                Files.createDirectories(uploadPath);
            }

            String filename = UUID.randomUUID().toString() + "_" + file.getOriginalFilename();
            Path filePath = uploadPath.resolve(filename);
            Files.copy(file.getInputStream(), filePath, StandardCopyOption.REPLACE_EXISTING);

            String avatarUrl = "/uploads/" + filename;
            
            // Actualizamos entidad y guardamos
            usuario.setAvatarUrl(avatarUrl);
            Usuario guardado = usuarioService.guardar(usuario);
            return ResponseEntity.ok(guardado);
        } catch (Exception e) {
            logger.error("Error al subir avatar", e);
            return ResponseEntity.internalServerError().build();
        }
    }
}
