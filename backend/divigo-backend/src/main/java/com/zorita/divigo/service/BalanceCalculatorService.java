package com.zorita.divigo.service;

import com.zorita.divigo.dto.TransferenciaDTO;
import com.zorita.divigo.entity.Gasto;
import com.zorita.divigo.entity.Usuario;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

@Service
public class BalanceCalculatorService {
    private static final Logger logger = LoggerFactory.getLogger(BalanceCalculatorService.class);

    /**
     * Calcula las transferencias mínimas necesarias para resolver todas las deudas
     * entre participantes de un grupo basado en los gastos registrados.
     */
    public List<TransferenciaDTO> calcularTransferenciasMinimas(List<Gasto> gastos) {
        logger.debug("Calculando transferencias mínimas para {} gastos", gastos.size());
        
        if (gastos.isEmpty()) {
            return new ArrayList<>();
        }

        // Map: usuarioId -> balance neto (positivo = acreedor, negativo = deudor)
        Map<Long, BalanceUsuario> balances = calcularBalances(gastos);
        
        logger.debug("Balances calculados: {}", balances);

        // Separar acreedores y deudores
        List<BalanceUsuario> acreedores = new ArrayList<>();
        List<BalanceUsuario> deudores = new ArrayList<>();

        for (BalanceUsuario balance : balances.values()) {
            if (balance.monto.compareTo(BigDecimal.ZERO) > 0) {
                acreedores.add(balance);
            } else if (balance.monto.compareTo(BigDecimal.ZERO) < 0) {
                deudores.add(balance);
                // Convertir a positivo para más fácil manejo
                balance.monto = balance.monto.negate();
            }
        }

        // Crear transferencias mínimas
        List<TransferenciaDTO> transferencias = new ArrayList<>();
        int acreedorIdx = 0;
        int deudorIdx = 0;

        while (acreedorIdx < acreedores.size() && deudorIdx < deudores.size()) {
            BalanceUsuario acreedor = acreedores.get(acreedorIdx);
            BalanceUsuario deudor = deudores.get(deudorIdx);

            // Determinar la cantidad a transferir (el mínimo de los dos)
            BigDecimal cantidad = acreedor.monto.compareTo(deudor.monto) < 0 
                    ? acreedor.monto 
                    : deudor.monto;

            // Crear la transferencia
            TransferenciaDTO transferencia = new TransferenciaDTO(
                    deudor.usuarioId,
                    deudor.nombre,
                    acreedor.usuarioId,
                    acreedor.nombre,
                    cantidad.setScale(2, RoundingMode.HALF_UP)
            );
            transferencias.add(transferencia);

            logger.debug("Transferencia: {} debe ${} a {}", 
                    deudor.nombre, cantidad, acreedor.nombre);

            // Restar las cantidades
            acreedor.monto = acreedor.monto.subtract(cantidad);
            deudor.monto = deudor.monto.subtract(cantidad);

            // Avanzar a la siguiente persona si no tiene más deuda
            if (acreedor.monto.compareTo(BigDecimal.ZERO) == 0) {
                acreedorIdx++;
            }
            if (deudor.monto.compareTo(BigDecimal.ZERO) == 0) {
                deudorIdx++;
            }
        }

        logger.debug("Total de transferencias calculadas: {}", transferencias.size());
        return transferencias;
    }

    /**
     * Calcula el balance neto para cada usuario
     * Retorna: Map<usuarioId, balance neto>
     * Positivo = acreedor (otros le deben dinero)
     * Negativo = deudor (él debe dinero)
     */
    private Map<Long, BalanceUsuario> calcularBalances(List<Gasto> gastos) {
        Map<Long, BalanceUsuario> balances = new HashMap<>();

        // Inicializar con todos los usuarios únicos de los gastos
        Set<Usuario> todosUsuarios = new HashSet<>();
        for (Gasto gasto : gastos) {
            todosUsuarios.add(gasto.getPagadoPor());
            todosUsuarios.addAll(gasto.getParticipantes());
        }

        for (Usuario usuario : todosUsuarios) {
            balances.put(usuario.getId(), new BalanceUsuario(usuario.getId(), usuario.getNombre()));
        }

        // Procesar cada gasto
        for (Gasto gasto : gastos) {
            BigDecimal montoTotal = gasto.getMonto();
            int cantidadParticipantes = gasto.getParticipantes().size();

            // Calcular lo que cada uno debe pagar
            BigDecimal partePorPersona = montoTotal.divide(
                    BigDecimal.valueOf(cantidadParticipantes),
                    2,
                    RoundingMode.HALF_UP
            );

            // El que pagó es acreedor
            BalanceUsuario balancePagador = balances.get(gasto.getPagadoPor().getId());
            balancePagador.monto = balancePagador.monto.add(montoTotal);

            // Cada participante es deudor por su parte
            for (Usuario participante : gasto.getParticipantes()) {
                BalanceUsuario balanceParticipante = balances.get(participante.getId());
                balanceParticipante.monto = balanceParticipante.monto.subtract(partePorPersona);
            }
        }

        return balances;
    }

    /**
     * Clase auxiliar para almacenar información de balance de un usuario
     */
    private static class BalanceUsuario {
        Long usuarioId;
        String nombre;
        BigDecimal monto;

        BalanceUsuario(Long usuarioId, String nombre) {
            this.usuarioId = usuarioId;
            this.nombre = nombre;
            this.monto = BigDecimal.ZERO;
        }

        @Override
        public String toString() {
            return nombre + ": " + monto;
        }
    }
}
