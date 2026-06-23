package com.zorita.divigo.dto;

import java.util.List;

public class GrupoDetalleDTO {
    private Long id;
    private String nombre;
    private List<UsuarioDTO> participantes;
    private List<MovimientoDTO> movimientos;
    private List<TransferenciaDTO> transferencias;

    public GrupoDetalleDTO(Long id, String nombre, List<UsuarioDTO> participantes, List<MovimientoDTO> movimientos, List<TransferenciaDTO> transferencias) {
        this.id = id;
        this.nombre = nombre;
        this.participantes = participantes;
        this.movimientos = movimientos;
        this.transferencias = transferencias;
    }

    public Long getId() { return id; }
    public String getNombre() { return nombre; }
    public List<UsuarioDTO> getParticipantes() { return participantes; }
    public List<MovimientoDTO> getMovimientos() { return movimientos; }
    public List<TransferenciaDTO> getTransferencias() { return transferencias; }
}
