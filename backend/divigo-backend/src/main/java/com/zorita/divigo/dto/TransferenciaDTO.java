package com.zorita.divigo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class TransferenciaDTO {
    private Long deudorId;
    private String deudorNombre;
    private Long acreedorId;
    private String acreedorNombre;
    private BigDecimal monto;

    public TransferenciaDTO(String deudorNombre, String acreedorNombre, BigDecimal monto) {
        this.deudorNombre = deudorNombre;
        this.acreedorNombre = acreedorNombre;
        this.monto = monto;
    }
}
