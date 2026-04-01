package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoVIDEO;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoVideoRepository extends JpaRepository<BoVIDEO, BoVIDEO.Id> {

    List<BoVIDEO> findByBoardnameAndIdx(String boardname, Long idx);
}
