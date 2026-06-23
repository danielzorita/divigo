package com.zorita.divigo.dto;

import com.zorita.divigo.entity.Usuario;

public class UsuarioDTO {
    private Long id;
    private String nombre;
    private String email;
    private String avatarUrl;

    public UsuarioDTO() {}

    public UsuarioDTO(Long id, String nombre, String email, String avatarUrl) {
        this.id = id;
        this.nombre = nombre;
        this.email = email;
        this.avatarUrl = avatarUrl;
    }

    public static UsuarioDTO fromEntity(Usuario usuario) {
        if (usuario == null) return null;
        return new UsuarioDTO(usuario.getId(), usuario.getNombre(), usuario.getEmail(), usuario.getAvatarUrl());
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

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getAvatarUrl() {
        return avatarUrl;
    }

    public void setAvatarUrl(String avatarUrl) {
        this.avatarUrl = avatarUrl;
    }
}
