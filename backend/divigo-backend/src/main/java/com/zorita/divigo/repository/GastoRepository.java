package com.zorita.divigo.repository;

import com.zorita.divigo.entity.Gasto;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface GastoRepository extends JpaRepository<Gasto, Long> {
    List<Gasto> findByGrupoId(Long grupoId);
    
    Page<Gasto> findByGrupoId(Long grupoId, Pageable pageable);

    @Query("SELECT g FROM Gasto g JOIN g.participantes p WHERE p.id = :usuarioId ORDER BY g.fecha DESC")
    List<Gasto> findUltimosGastosPorUsuarioId(@Param("usuarioId") Long usuarioId, Pageable pageable);
}
