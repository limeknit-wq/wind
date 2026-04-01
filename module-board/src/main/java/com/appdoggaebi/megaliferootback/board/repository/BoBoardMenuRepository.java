package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDMenu;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoBoardMenuRepository extends JpaRepository<BoBOARDMenu, Long> {

    List<BoBOARDMenu> findByDelynOrderByIdxDesc(Integer delyn);

    List<BoBOARDMenu> findByCategory(String category);
}
