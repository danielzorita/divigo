package com.zorita.divigo.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class MovimientoDTO {
    private Long id;
    private String descripcion;
    private BigDecimal monto;
    private boolean pagadoPorMi;
    private String categoria;
    private LocalDateTime fecha;

    public MovimientoDTO(Long id, String descripcion, BigDecimal monto, boolean pagadoPorMi, String categoria, LocalDateTime fecha) {
        this.id = id;
        this.descripcion = descripcion;
        this.monto = monto;
        this.pagadoPorMi = pagadoPorMi;
        this.categoria = categoria;
        this.fecha = fecha;
    }

    // Getters y Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }
    public BigDecimal getMonto() { return monto; }
    public void setMonto(BigDecimal monto) { this.monto = monto; }
    public boolean isPagadoPorMi() { return pagadoPorMi; }
    public void setPagadoPorMi(boolean pagadoPorMi) { this.pagadoPorMi = pagadoPorMi; }
    public String getCategoria() { return categoria; }
    public void setCategoria(String categoria) { this.categoria = categoria; }
    public LocalDateTime getFecha() { return fecha; }
    public void setFecha(LocalDateTime fecha) { this.fecha = fecha; }
}
