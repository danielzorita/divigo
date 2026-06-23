package com.zorita.divigo.dto;

import java.math.BigDecimal;
import java.util.List;

public class GrupoResumenDTO {
    private Long id;
    private String nombre;
    private BigDecimal saldoUsuario; // Positivo (te deben) o negativo (debes)
    private int totalParticipantes;
    private List<String> avataresParticipantes;

    public GrupoResumenDTO(Long id, String nombre, BigDecimal saldoUsuario, int totalParticipantes, List<String> avataresParticipantes) {
        this.id = id;
        this.nombre = nombre;
        this.saldoUsuario = saldoUsuario;
        this.totalParticipantes = totalParticipantes;
        this.avataresParticipantes = avataresParticipantes;
    }

    // Getters y Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public BigDecimal getSaldoUsuario() { return saldoUsuario; }
    public void setSaldoUsuario(BigDecimal saldoUsuario) { this.saldoUsuario = saldoUsuario; }
    public int getTotalParticipantes() { return totalParticipantes; }
    public void setTotalParticipantes(int totalParticipantes) { this.totalParticipantes = totalParticipantes; }
    public List<String> getAvataresParticipantes() { return avataresParticipantes; }
    public void setAvataresParticipantes(List<String> avataresParticipantes) { this.avataresParticipantes = avataresParticipantes; }
}
