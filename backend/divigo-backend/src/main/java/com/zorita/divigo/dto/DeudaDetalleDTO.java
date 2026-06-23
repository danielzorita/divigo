package com.zorita.divigo.dto;

import java.math.BigDecimal;

public class DeudaDetalleDTO {
    private Long otroUsuarioId;
    private String nombreOtroUsuario;
    private String avatarUrl;
    private BigDecimal monto;

    public DeudaDetalleDTO(Long otroUsuarioId, String nombreOtroUsuario, String avatarUrl, BigDecimal monto) {
        this.otroUsuarioId = otroUsuarioId;
        this.nombreOtroUsuario = nombreOtroUsuario;
        this.avatarUrl = avatarUrl;
        this.monto = monto;
    }

    public Long getOtroUsuarioId() { return otroUsuarioId; }
    public String getNombreOtroUsuario() { return nombreOtroUsuario; }
    public String getAvatarUrl() { return avatarUrl; }
    public BigDecimal getMonto() { return monto; }
}
