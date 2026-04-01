package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDIsRead;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface BoBoardIsReadRepository extends JpaRepository<BoBOARDIsRead, BoBOARDIsRead.Id> {

    List<BoBOARDIsRead> findByBoardIdAndBoardIdx(String boardId, Long boardIdx);

    Optional<BoBOARDIsRead> findByBoardIdAndBoardIdxAndNoEmp(String boardId, Long boardIdx, String noEmp);
}
