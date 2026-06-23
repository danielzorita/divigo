package com.zorita.divigo.dto;

import java.math.BigDecimal;
import java.util.List;

public class DashboardDTO {
    private BigDecimal teDeben;
    private BigDecimal debes;
    private List<GrupoResumenDTO> grupos;
    private List<MovimientoDTO> ultimosMovimientos;

    public DashboardDTO(BigDecimal teDeben, BigDecimal debes, List<GrupoResumenDTO> grupos, List<MovimientoDTO> ultimosMovimientos) {
        this.teDeben = teDeben;
        this.debes = debes;
        this.grupos = grupos;
        this.ultimosMovimientos = ultimosMovimientos;
    }

    public BigDecimal getTeDeben() {
        return teDeben;
    }

    public void setTeDeben(BigDecimal teDeben) {
        this.teDeben = teDeben;
    }

    public BigDecimal getDebes() {
        return debes;
    }

    public void setDebes(BigDecimal debes) {
        this.debes = debes;
    }

    public List<GrupoResumenDTO> getGrupos() { return grupos; }
    public void setGrupos(List<GrupoResumenDTO> grupos) { this.grupos = grupos; }
    public List<MovimientoDTO> getUltimosMovimientos() { return ultimosMovimientos; }
    public void setUltimosMovimientos(List<MovimientoDTO> ultimosMovimientos) { this.ultimosMovimientos = ultimosMovimientos; }
}
