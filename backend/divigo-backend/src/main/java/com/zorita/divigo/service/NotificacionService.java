package com.zorita.divigo.service;

import com.zorita.divigo.entity.Notificacion;
import com.zorita.divigo.entity.Usuario;
import com.zorita.divigo.repository.NotificacionRepository;
import com.zorita.divigo.repository.UsuarioRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class NotificacionService {
    private final NotificacionRepository notificacionRepository;
    private final UsuarioRepository usuarioRepository;

    public NotificacionService(NotificacionRepository notificacionRepository, UsuarioRepository usuarioRepository) {
        this.notificacionRepository = notificacionRepository;
        this.usuarioRepository = usuarioRepository;
    }

    @Transactional
    public void crearNotificacion(Long usuarioId, String mensaje, String tipo) {
        Usuario usuario = usuarioRepository.findById(usuarioId).orElse(null);
        if (usuario != null) {
            Notificacion notificacion = new Notificacion();
            notificacion.setUsuario(usuario);
            notificacion.setMensaje(mensaje);
            notificacion.setFecha(LocalDateTime.now());
            notificacion.setTipo(tipo);
            notificacionRepository.save(notificacion);
        }
    }

    @Transactional(readOnly = true)
    public List<Notificacion> obtenerNotificacionesUsuario(Long usuarioId) {
        return notificacionRepository.findByUsuario_IdOrderByFechaDesc(usuarioId);
    }
}
