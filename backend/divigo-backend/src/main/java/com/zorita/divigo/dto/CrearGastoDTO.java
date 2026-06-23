package com.zorita.divigo.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
public class CrearGastoDTO {

    @NotBlank(message = "La descripción no puede estar vacía")
    @Size(min = 3, max = 255, message = "La descripción debe tener entre 3 y 255 caracteres")
    private String descripcion;

    @NotNull(message = "El monto es requerido")
    @Positive(message = "El monto debe ser mayor a 0")
    @DecimalMax(value = "999999.99", message = "El monto no puede exceder 999,999.99")
    private BigDecimal monto;

    @NotNull(message = "El grupo es requerido")
    private Long grupoId;

    @NotNull(message = "El usuario que paga es requerido")
    private Long pagadoPorId;

    @NotEmpty(message = "Debe haber al menos un participante")
    private List<Long> participantesIds;

    private String categoria;

    private java.time.LocalDateTime fecha;
}
