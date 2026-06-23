package com.zorita.divigo.dto;

import java.math.BigDecimal;

public class BalanceDTO {

    private String deudor;
    private String acreedor;
    private BigDecimal cantidad;

    public BalanceDTO() {
    }

    public BalanceDTO(String deudor, String acreedor, BigDecimal cantidad) {
        this.deudor = deudor;
        this.acreedor = acreedor;
        this.cantidad = cantidad;
    }

    public String getDeudor() {
        return deudor;
    }

    public void setDeudor(String deudor) {
        this.deudor = deudor;
    }

    public String getAcreedor() {
        return acreedor;
    }

    public void setAcreedor(String acreedor) {
        this.acreedor = acreedor;
    }

    public BigDecimal getCantidad() {
        return cantidad;
    }

    public void setCantidad(BigDecimal cantidad) {
        this.cantidad = cantidad;
    }
}
