package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDHis;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoBoardHisRepository extends JpaRepository<BoBOARDHis, Long> {

    List<BoBOARDHis> findByBoardIdAndIdx(String boardId, Long idx);

    List<BoBOARDHis> findByNoEmp(String noEmp);
}
