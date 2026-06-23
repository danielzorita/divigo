package com.zorita.divigo.service;

import com.zorita.divigo.dto.TransferenciaDTO;
import com.zorita.divigo.entity.Gasto;
import com.zorita.divigo.entity.Usuario;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertEquals;

class BalanceCalculatorServiceTest {

    private BalanceCalculatorService calculatorService;

    @BeforeEach
    void setUp() {
        calculatorService = new BalanceCalculatorService();
    }

    @Test
    void calcularTransferenciasMinimas_DosUsuariosUnGasto_UnUsuarioDebeAlOtro() {
        // Arrange
        Usuario u1 = new Usuario(); u1.setId(1L); u1.setNombre("Juan");
        Usuario u2 = new Usuario(); u2.setId(2L); u2.setNombre("Pedro");

        Gasto gasto = new Gasto();
        gasto.setMonto(new BigDecimal("100.00"));
        gasto.setPagadoPor(u1);
        gasto.setParticipantes(new HashSet<>(Arrays.asList(u1, u2)));

        List<Gasto> gastos = Arrays.asList(gasto);

        // Act
        List<TransferenciaDTO> transferencias = calculatorService.calcularTransferenciasMinimas(gastos);

        // Assert
        assertEquals(1, transferencias.size());
        TransferenciaDTO t = transferencias.get(0);
        assertEquals(2L, t.getDeudorId());
        assertEquals("Pedro", t.getDeudorNombre());
        assertEquals(1L, t.getAcreedorId());
        assertEquals("Juan", t.getAcreedorNombre());
        assertEquals(new BigDecimal("50.00"), t.getMonto());
    }

    @Test
    void calcularTransferenciasMinimas_TresUsuariosDeudasSeAnulan() {
        // Arrange
        Usuario u1 = new Usuario(); u1.setId(1L); u1.setNombre("Juan");
        Usuario u2 = new Usuario(); u2.setId(2L); u2.setNombre("Pedro");
        Usuario u3 = new Usuario(); u3.setId(3L); u3.setNombre("Maria");

        // Gasto 1: Juan paga 90 por los tres (Cada uno debe 30. Juan pagó 90. Pedro y Maria deben 30 a Juan)
        Gasto gasto1 = new Gasto();
        gasto1.setMonto(new BigDecimal("90.00"));
        gasto1.setPagadoPor(u1);
        gasto1.setParticipantes(new HashSet<>(Arrays.asList(u1, u2, u3)));

        // Gasto 2: Pedro paga 90 por los tres (Cada uno debe 30. Pedro pagó 90)
        Gasto gasto2 = new Gasto();
        gasto2.setMonto(new BigDecimal("90.00"));
        gasto2.setPagadoPor(u2);
        gasto2.setParticipantes(new HashSet<>(Arrays.asList(u1, u2, u3)));

        // Gasto 3: Maria paga 90 por los tres
        Gasto gasto3 = new Gasto();
        gasto3.setMonto(new BigDecimal("90.00"));
        gasto3.setPagadoPor(u3);
        gasto3.setParticipantes(new HashSet<>(Arrays.asList(u1, u2, u3)));

        List<Gasto> gastos = Arrays.asList(gasto1, gasto2, gasto3);

        // Act
        List<TransferenciaDTO> transferencias = calculatorService.calcularTransferenciasMinimas(gastos);

        // Assert
        // Nadie debe nada porque todos pagaron lo mismo por todos
        assertEquals(0, transferencias.size());
    }
}
