package com.appdoggaebi.megaliferootback.board.domain.dto;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDMenu;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoBoardPost {

    private Long idx;
    private Long parentIDX;
    private Integer parentSEQ;
    private Integer parentLVL;
    private String category;
    private Integer usenotice;
    private Integer gseq;
    private String noticefrom;
    private String noticeto;
    private Integer useimportant;
    private String noEmp;
    private String title;
    private String contents;
    private String readlevel;
    private String orgread;
    private Integer replycount;
    private Integer readcount;
    private Integer filecount;
    private Integer vote;
    private Integer delyn;
    private Integer movegbn;
    private String sndBoardid;
    private String orgBoardid;
    private Long orgIdx;
    private String adminId;
    private Long menuIdx;
    private String movieurl;
    private Integer filedownyn;
    private LocalDateTime regdate;
    private LocalDateTime editdate;
    private String editNoEmp;
    private String regName;
    private String editName;

    /**
     * Native query 결과에서 DtoBoardPost 생성
     * SELECT IDX, CATEGORY, TITLE, READCOUNT, NO_EMP, REGDATE, EDITDATE, EDIT_NO_EMP, FILECOUNT, REPLYCOUNT, REG_NAME, EDIT_NAME 순서
     */
    public static DtoBoardPost fromNativeQuery(Object[] row) {
        DtoBoardPost dto = new DtoBoardPost();
        dto.idx = row[0] != null ? ((Number) row[0]).longValue() : null;
        dto.category = row[1] != null ? row[1].toString() : null;
        dto.title = row[2] != null ? row[2].toString() : null;
        dto.readcount = row[3] != null ? ((Number) row[3]).intValue() : 0;
        dto.noEmp = row[4] != null ? row[4].toString() : null;
        if (row[5] != null) {
            if (row[5] instanceof java.sql.Timestamp) {
                dto.regdate = ((java.sql.Timestamp) row[5]).toLocalDateTime();
            }
        }
        if (row[6] != null) {
            if (row[6] instanceof java.sql.Timestamp) {
                dto.editdate = ((java.sql.Timestamp) row[6]).toLocalDateTime();
            }
        }
        dto.editNoEmp = row.length > 7 && row[7] != null ? row[7].toString() : null;
        dto.filecount = row.length > 8 && row[8] != null ? ((Number) row[8]).intValue() : 0;
        dto.replycount = row.length > 9 && row[9] != null ? ((Number) row[9]).intValue() : 0;
        dto.regName = row.length > 10 && row[10] != null ? row[10].toString() : null;
        dto.editName = row.length > 11 && row[11] != null ? row[11].toString() : null;
        return dto;
    }

    public DtoBoardPost() {}

    public DtoBoardPost(BoBOARDMenu entity) {
        this.idx = entity.getIdx();
        this.parentIDX = entity.getParentIDX();
        this.parentSEQ = entity.getParentSEQ();
        this.parentLVL = entity.getParentLVL();
        this.category = entity.getCategory();
        this.usenotice = entity.getUsenotice();
        this.gseq = entity.getGseq();
        this.noticefrom = entity.getNoticefrom();
        this.noticeto = entity.getNoticeto();
        this.useimportant = entity.getUseimportant();
        this.noEmp = entity.getNoEmp();
        this.title = entity.getTitle();
        this.contents = entity.getContents();
        this.readlevel = entity.getReadlevel();
        this.orgread = entity.getOrgread();
        this.replycount = entity.getReplycount();
        this.readcount = entity.getReadcount();
        this.filecount = entity.getFilecount();
        this.vote = entity.getVote();
        this.delyn = entity.getDelyn();
        this.movegbn = entity.getMovegbn();
        this.sndBoardid = entity.getSndBoardid();
        this.orgBoardid = entity.getOrgBoardid();
        this.orgIdx = entity.getOrgIdx();
        this.adminId = entity.getAdminId();
        this.menuIdx = entity.getMenuIdx();
        this.movieurl = entity.getMovieurl();
        this.filedownyn = entity.getFiledownyn();
        this.regdate = entity.getRegdate();
        this.editdate = entity.getEditdate();
    }
}
