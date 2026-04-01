package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDPayEx;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface BoBoardPayExRepository extends JpaRepository<BoBOARDPayEx, Long> {

    Page<BoBOARDPayEx> findByDelynOrderByIdxDesc(Integer delyn, Pageable pageable);
}
