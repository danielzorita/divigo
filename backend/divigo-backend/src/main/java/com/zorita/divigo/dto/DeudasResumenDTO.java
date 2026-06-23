package com.zorita.divigo.dto;

import java.math.BigDecimal;
import java.util.List;

public class DeudasResumenDTO {
    private List<DeudaDetalleDTO> misDeudas;
    private List<DeudaDetalleDTO> meDeben;

    public DeudasResumenDTO(List<DeudaDetalleDTO> misDeudas, List<DeudaDetalleDTO> meDeben) {
        this.misDeudas = misDeudas;
        this.meDeben = meDeben;
    }

    public List<DeudaDetalleDTO> getMisDeudas() { return misDeudas; }
    public List<DeudaDetalleDTO> getMeDeben() { return meDeben; }
}
