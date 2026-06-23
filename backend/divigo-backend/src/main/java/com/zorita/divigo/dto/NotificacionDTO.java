package com.zorita.divigo.dto;

import com.zorita.divigo.entity.Notificacion;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class NotificacionDTO {
    private Long id;
    private String mensaje;
    private LocalDateTime fecha;
    private boolean leida;
    private String tipo;

    public static NotificacionDTO fromEntity(Notificacion notificacion) {
        NotificacionDTO dto = new NotificacionDTO();
        dto.setId(notificacion.getId());
        dto.setMensaje(notificacion.getMensaje());
        dto.setFecha(notificacion.getFecha());
        dto.setLeida(notificacion.isLeida());
        dto.setTipo(notificacion.getTipo());
        return dto;
    }
}
