package com.zorita.divigo.repository;

import com.zorita.divigo.entity.Grupo;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface GrupoRepository extends JpaRepository<Grupo, Long> {
    @EntityGraph(attributePaths = {"usuarios"})
    List<Grupo> findAll();

    @EntityGraph(attributePaths = {"usuarios"})
    Optional<Grupo> findById(Long id);

    @EntityGraph(attributePaths = {"usuarios"})
    List<Grupo> findByUsuarios_Email(String email);
}
