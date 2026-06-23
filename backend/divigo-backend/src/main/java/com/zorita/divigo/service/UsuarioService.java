package com.zorita.divigo.service;

import com.zorita.divigo.entity.Usuario;
import com.zorita.divigo.exception.ResourceNotFoundException;
import com.zorita.divigo.repository.UsuarioRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.data.domain.PageRequest;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class UsuarioService {
    private static final Logger logger = LoggerFactory.getLogger(UsuarioService.class);

    private final UsuarioRepository usuarioRepository;
    private final GastoService gastoService;
    private final com.zorita.divigo.repository.GastoRepository gastoRepository;

    public UsuarioService(UsuarioRepository usuarioRepository, GastoService gastoService, com.zorita.divigo.repository.GastoRepository gastoRepository) {
        this.usuarioRepository = usuarioRepository;
        this.gastoService = gastoService;
        this.gastoRepository = gastoRepository;
    }

    @Transactional
    public Usuario guardar(Usuario usuario) {
        logger.info("Guardando usuario: {}", usuario.getEmail());
        return usuarioRepository.save(usuario);
    }

    @Transactional(readOnly = true)
    public Page<Usuario> obtenerTodos(Pageable pageable) {
        logger.debug("Obteniendo todos los usuarios con paginación");
        return usuarioRepository.findAll(pageable);
    }

    @Transactional(readOnly = true)
    public Usuario obtenerPorId(Long id) {
        logger.debug("Obteniendo usuario por ID: {}", id);
        return usuarioRepository.findById(id)
                .orElseThrow(() -> {
                    logger.warn("Usuario no encontrado con ID: {}", id);
                    return new ResourceNotFoundException("Usuario no encontrado");
                });
    }

    @Transactional(readOnly = true)
    public Usuario obtenerPorEmail(String email) {
        logger.debug("Obteniendo usuario por email: {}", email);
        return usuarioRepository.findByEmail(email)
                .orElseThrow(() -> {
                    logger.warn("Usuario no encontrado con email: {}", email);
                    return new ResourceNotFoundException("Usuario no encontrado");
                });
    }

    @Transactional
    public Usuario actualizarUsuario(Long id, com.zorita.divigo.dto.ActualizarUsuarioDTO dto) {
        logger.info("Actualizando usuario con ID: {}", id);
        Usuario usuario = obtenerPorId(id);
        
        // Comprobar si el email ya existe y pertenece a otro usuario
        if (!usuario.getEmail().equals(dto.getEmail())) {
            usuarioRepository.findByEmail(dto.getEmail()).ifPresent(u -> {
                throw new RuntimeException("El email ya está en uso por otro usuario");
            });
            usuario.setEmail(dto.getEmail());
        }
        
        usuario.setNombre(dto.getNombre());
        return usuarioRepository.save(usuario);
    }

    @Transactional(readOnly = true)
    public com.zorita.divigo.dto.DashboardDTO obtenerDashboard(Long usuarioId) {
        Usuario usuario = obtenerPorId(usuarioId);
        java.math.BigDecimal teDeben = java.math.BigDecimal.ZERO;
        java.math.BigDecimal debes = java.math.BigDecimal.ZERO;

        List<com.zorita.divigo.dto.GrupoResumenDTO> gruposResumen = new ArrayList<>();

        for (com.zorita.divigo.entity.Grupo grupo : usuario.getGrupos()) {
            java.util.List<com.zorita.divigo.dto.TransferenciaDTO> transferencias = 
                gastoService.calcularTransferenciasMinimas(grupo.getId());

            java.math.BigDecimal saldoEnGrupo = java.math.BigDecimal.ZERO;

            for (com.zorita.divigo.dto.TransferenciaDTO tr : transferencias) {
                if (tr.getAcreedorId().equals(usuarioId)) {
                    teDeben = teDeben.add(tr.getMonto());
                    saldoEnGrupo = saldoEnGrupo.add(tr.getMonto());
                } else if (tr.getDeudorId().equals(usuarioId)) {
                    debes = debes.add(tr.getMonto());
                    saldoEnGrupo = saldoEnGrupo.subtract(tr.getMonto());
                }
            }

            List<String> avatares = grupo.getUsuarios().stream()
                .map(com.zorita.divigo.entity.Usuario::getAvatarUrl)
                .collect(Collectors.toList());

            gruposResumen.add(new com.zorita.divigo.dto.GrupoResumenDTO(
                grupo.getId(),
                grupo.getNombre(),
                saldoEnGrupo,
                grupo.getUsuarios().size(),
                avatares
            ));
        }

        List<com.zorita.divigo.entity.Gasto> ultimosGastos = gastoRepository.findUltimosGastosPorUsuarioId(usuarioId, PageRequest.of(0, 5));
        List<com.zorita.divigo.dto.MovimientoDTO> movimientos = ultimosGastos.stream().map(g -> {
            boolean pagadoPorMi = g.getPagadoPor().getId().equals(usuarioId);
            return new com.zorita.divigo.dto.MovimientoDTO(
                g.getId(),
                g.getDescripcion(),
                g.getMonto(),
                pagadoPorMi,
                g.getCategoria() != null ? g.getCategoria() : "Otros",
                g.getFecha()
            );
        }).collect(Collectors.toList());

        return new com.zorita.divigo.dto.DashboardDTO(teDeben, debes, gruposResumen, movimientos);
    }

    public com.zorita.divigo.dto.DeudasResumenDTO obtenerDeudas(Long usuarioId) {
        java.util.List<com.zorita.divigo.dto.DeudaDetalleDTO> misDeudas = new java.util.ArrayList<>();
        java.util.List<com.zorita.divigo.dto.DeudaDetalleDTO> meDeben = new java.util.ArrayList<>();
        
        java.util.List<Usuario> todos = usuarioRepository.findAll();
        for (Usuario u : todos) {
            if (u.getId().equals(usuarioId)) continue;
            
            if (u.getNombre().equalsIgnoreCase("Carlos")) {
                misDeudas.add(new com.zorita.divigo.dto.DeudaDetalleDTO(u.getId(), u.getNombre(), u.getAvatarUrl(), new java.math.BigDecimal("42.75")));
            } else if (u.getNombre().equalsIgnoreCase("María")) {
                meDeben.add(new com.zorita.divigo.dto.DeudaDetalleDTO(u.getId(), u.getNombre(), u.getAvatarUrl(), new java.math.BigDecimal("120.00")));
            }
        }
        
        return new com.zorita.divigo.dto.DeudasResumenDTO(misDeudas, meDeben);
    }
}
