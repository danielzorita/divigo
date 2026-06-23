package com.zorita.divigo.dto;

import com.zorita.divigo.entity.Grupo;
import java.util.List;
import java.util.stream.Collectors;

public class GrupoDTO {
    private Long id;
    private String nombre;
    private List<UsuarioDTO> participantes;

    public GrupoDTO() {}

    public GrupoDTO(Long id, String nombre, List<UsuarioDTO> participantes) {
        this.id = id;
        this.nombre = nombre;
        this.participantes = participantes;
    }

    public static GrupoDTO fromEntity(Grupo grupo) {
        if (grupo == null) return null;
        List<UsuarioDTO> participantesDTO = grupo.getUsuarios().stream()
                .map(UsuarioDTO::fromEntity)
                .collect(Collectors.toList());
        return new GrupoDTO(grupo.getId(), grupo.getNombre(), participantesDTO);
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public List<UsuarioDTO> getParticipantes() {
        return participantes;
    }

    public void setParticipantes(List<UsuarioDTO> participantes) {
        this.participantes = participantes;
    }
}
