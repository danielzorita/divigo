package com.zorita.divigo.service;

import com.zorita.divigo.dto.CrearGastoDTO;
import com.zorita.divigo.dto.TransferenciaDTO;
import com.zorita.divigo.entity.Gasto;
import com.zorita.divigo.entity.Grupo;
import com.zorita.divigo.entity.Usuario;
import com.zorita.divigo.exception.ResourceNotFoundException;
import com.zorita.divigo.repository.GastoRepository;
import com.zorita.divigo.repository.GrupoRepository;
import com.zorita.divigo.repository.UsuarioRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.*;

@Service
public class GastoService {
    private static final Logger logger = LoggerFactory.getLogger(GastoService.class);

    private final GastoRepository gastoRepository;
    private final GrupoRepository grupoRepository;
    private final UsuarioRepository usuarioRepository;
    private final BalanceCalculatorService balanceCalculatorService;
    private final NotificacionService notificacionService;

    public GastoService(
            GastoRepository gastoRepository,
            GrupoRepository grupoRepository,
            UsuarioRepository usuarioRepository,
            BalanceCalculatorService balanceCalculatorService,
            NotificacionService notificacionService
    ) {
        this.gastoRepository = gastoRepository;
        this.grupoRepository = grupoRepository;
        this.usuarioRepository = usuarioRepository;
        this.balanceCalculatorService = balanceCalculatorService;
        this.notificacionService = notificacionService;
    }

    @Transactional
    public Gasto crearGasto(CrearGastoDTO dto) {
        logger.info("Creando nuevo gasto para grupo: {}", dto.getGrupoId());

        Grupo grupo = grupoRepository.findById(dto.getGrupoId())
                .orElseThrow(() -> {
                    logger.warn("Grupo no encontrado: {}", dto.getGrupoId());
                    return new ResourceNotFoundException("Grupo no encontrado");
                });

        Usuario pagador = usuarioRepository.findById(dto.getPagadoPorId())
                .orElseThrow(() -> {
                    logger.warn("Usuario pagador no encontrado: {}", dto.getPagadoPorId());
                    return new ResourceNotFoundException("Usuario pagador no encontrado");
                });

        Set<Usuario> participantes = new HashSet<>();
        for (Long id : dto.getParticipantesIds()) {
            Usuario usuario = usuarioRepository.findById(id)
                    .orElseThrow(() -> {
                        logger.warn("Participante no encontrado: {}", id);
                        return new ResourceNotFoundException("Participante no encontrado");
                    });
            participantes.add(usuario);
        }

        Gasto gasto = new Gasto();
        gasto.setDescripcion(dto.getDescripcion());
        gasto.setMonto(dto.getMonto());
        gasto.setFecha(dto.getFecha() != null ? dto.getFecha() : LocalDateTime.now());
        gasto.setCategoria(dto.getCategoria());
        gasto.setGrupo(grupo);
        gasto.setPagadoPor(pagador);
        gasto.setParticipantes(participantes);

        Gasto gastoGuardado = gastoRepository.save(gasto);
        logger.info("Gasto creado exitosamente con ID: {}", gastoGuardado.getId());

        // Generar notificaciones
        BigDecimal cuota = gastoGuardado.getMonto().divide(new BigDecimal(participantes.size()), 2, RoundingMode.HALF_UP);
        for (Usuario p : participantes) {
            if (p.getId().equals(pagador.getId())) {
                BigDecimal totalOwed = gastoGuardado.getMonto().subtract(cuota);
                if (totalOwed.compareTo(BigDecimal.ZERO) > 0 && participantes.size() > 1) {
                    notificacionService.crearNotificacion(
                            p.getId(),
                            "Has añadido '" + gastoGuardado.getDescripcion() + "'. Te deben " + totalOwed + "€.",
                            "LE_DEBEN"
                    );
                }
            } else {
                notificacionService.crearNotificacion(
                        p.getId(),
                        pagador.getNombre() + " ha añadido '" + gastoGuardado.getDescripcion() + "'. Debes " + cuota + "€.",
                        "DEBE"
                );
            }
        }

        return gastoGuardado;
    }

    @Transactional(readOnly = true)
    public List<Gasto> obtenerPorGrupo(Long grupoId) {
        logger.debug("Obteniendo gastos para grupo: {}", grupoId);
        List<Gasto> gastos = gastoRepository.findByGrupoId(grupoId);
        gastos.forEach(g -> g.getParticipantes().size()); // Forzar inicialización
        return gastos;
    }

    @Transactional(readOnly = true)
    public Page<Gasto> obtenerPorGrupoPaginado(Long grupoId, Pageable pageable) {
        logger.debug("Obteniendo gastos paginados para grupo: {}", grupoId);
        Page<Gasto> gastos = gastoRepository.findByGrupoId(grupoId, pageable);
        gastos.forEach(g -> g.getParticipantes().size()); // Forzar inicialización
        return gastos;
    }

    @Transactional(readOnly = true)
    public List<TransferenciaDTO> calcularTransferenciasMinimas(Long grupoId) {
        logger.info("Calculando transferencias mínimas para grupo: {}", grupoId);
        
        List<Gasto> gastos = obtenerPorGrupo(grupoId);
        List<TransferenciaDTO> transferencias = balanceCalculatorService.calcularTransferenciasMinimas(gastos);
        
        logger.info("Total de transferencias calculadas para grupo {}: {}", grupoId, transferencias.size());
        return transferencias;
    }

    @Transactional
    public void eliminarGasto(Long gastoId) {
        logger.info("Eliminando gasto: {}", gastoId);
        
        Gasto gasto = gastoRepository.findById(gastoId)
                .orElseThrow(() -> {
                    logger.warn("Gasto no encontrado: {}", gastoId);
                    return new ResourceNotFoundException("Gasto no encontrado");
                });

        gastoRepository.delete(gasto);
        logger.info("Gasto eliminado exitosamente: {}", gastoId);
    }
}
