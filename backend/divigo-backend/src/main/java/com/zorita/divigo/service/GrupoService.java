package com.zorita.divigo.service;

import com.zorita.divigo.entity.Grupo;
import com.zorita.divigo.entity.Usuario;
import com.zorita.divigo.exception.ResourceNotFoundException;
import com.zorita.divigo.repository.GrupoRepository;
import com.zorita.divigo.repository.UsuarioRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class GrupoService {
    private static final Logger logger = LoggerFactory.getLogger(GrupoService.class);

    private final GrupoRepository grupoRepository;
    private final UsuarioRepository usuarioRepository;

    public GrupoService(
            GrupoRepository grupoRepository,
            UsuarioRepository usuarioRepository
    ) {
        this.grupoRepository = grupoRepository;
        this.usuarioRepository = usuarioRepository;
    }

    @Transactional
    public Grupo guardar(Grupo grupo, String userEmail) {
        logger.info("Guardando grupo: {} por usuario: {}", grupo.getNombre(), userEmail);
        Usuario creador = usuarioRepository.findByEmail(userEmail)
                .orElseThrow(() -> new ResourceNotFoundException("Usuario no encontrado"));
        grupo.getUsuarios().add(creador);
        return grupoRepository.save(grupo);
    }

    @Transactional(readOnly = true)
    public List<Grupo> obtenerTodos() {
        logger.debug("Obteniendo todos los grupos");
        return grupoRepository.findAll();
    }

    @Transactional(readOnly = true)
    public List<Grupo> obtenerPorUsuario(String email) {
        logger.debug("Obteniendo grupos para el usuario: {}", email);
        return grupoRepository.findByUsuarios_Email(email);
    }

    @Transactional(readOnly = true)
    public Page<Grupo> obtenerTodos(Pageable pageable) {
        logger.debug("Obteniendo grupos con paginación");
        return grupoRepository.findAll(pageable);
    }

    @Transactional(readOnly = true)
    public Grupo obtenerPorId(Long id) {
        logger.debug("Obteniendo grupo por ID: {}", id);
        return grupoRepository.findById(id)
                .orElseThrow(() -> {
                    logger.warn("Grupo no encontrado: {}", id);
                    return new ResourceNotFoundException("Grupo no encontrado");
                });
    }

    @Transactional
    public Grupo agregarUsuario(Long grupoId, Long usuarioId) {
        logger.info("Agregando usuario {} al grupo {}", usuarioId, grupoId);

        Grupo grupo = grupoRepository.findById(grupoId)
                .orElseThrow(() -> {
                    logger.warn("Grupo no encontrado: {}", grupoId);
                    return new ResourceNotFoundException("Grupo no encontrado");
                });

        Usuario usuario = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> {
                    logger.warn("Usuario no encontrado: {}", usuarioId);
                    return new ResourceNotFoundException("Usuario no encontrado");
                });

        grupo.getUsuarios().add(usuario);
        logger.info("Usuario agregado exitosamente al grupo");
        return grupoRepository.save(grupo);
    }

    @Transactional
    public Grupo removerUsuario(Long grupoId, Long usuarioId) {
        logger.info("Removiendo usuario {} del grupo {}", usuarioId, grupoId);

        Grupo grupo = grupoRepository.findById(grupoId)
                .orElseThrow(() -> {
                    logger.warn("Grupo no encontrado: {}", grupoId);
                    return new ResourceNotFoundException("Grupo no encontrado");
                });

        Usuario usuario = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> {
                    logger.warn("Usuario no encontrado: {}", usuarioId);
                    return new ResourceNotFoundException("Usuario no encontrado");
                });

        grupo.getUsuarios().remove(usuario);
        logger.info("Usuario removido exitosamente del grupo");
        return grupoRepository.save(grupo);
    }
}
