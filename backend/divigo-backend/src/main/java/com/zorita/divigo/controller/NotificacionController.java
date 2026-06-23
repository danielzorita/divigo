package com.zorita.divigo.controller;

import com.zorita.divigo.dto.NotificacionDTO;
import com.zorita.divigo.entity.Notificacion;
import com.zorita.divigo.service.NotificacionService;
import com.zorita.divigo.service.UsuarioService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/notificaciones")
public class NotificacionController {
    private static final Logger logger = LoggerFactory.getLogger(NotificacionController.class);

    private final NotificacionService notificacionService;
    private final UsuarioService usuarioService;

    public NotificacionController(NotificacionService notificacionService, UsuarioService usuarioService) {
        this.notificacionService = notificacionService;
        this.usuarioService = usuarioService;
    }

    @GetMapping
    public ResponseEntity<List<NotificacionDTO>> obtenerNotificaciones(Authentication authentication) {
        String email = authentication.getName();
        logger.info("GET /api/notificaciones - Obteniendo notificaciones para {}", email);
        
        com.zorita.divigo.entity.Usuario usuario = usuarioService.obtenerPorEmail(email);
        List<Notificacion> notificaciones = notificacionService.obtenerNotificacionesUsuario(usuario.getId());
        
        List<NotificacionDTO> dto = notificaciones.stream()
                .map(NotificacionDTO::fromEntity)
                .collect(Collectors.toList());
                
        return ResponseEntity.ok(dto);
    }
}
