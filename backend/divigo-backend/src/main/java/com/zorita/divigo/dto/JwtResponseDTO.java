package com.zorita.divigo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class JwtResponseDTO {
    private String token;
    private String tokenType = "Bearer";
    private Long userId;
    private String nombre;
    private String email;
}
