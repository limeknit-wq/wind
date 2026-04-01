package com.appdoggaebi.megaliferootback.system.service;

import com.appdoggaebi.megaliferootback.system.domain.dto.DtoPopup;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyPOPUP;
import com.appdoggaebi.megaliferootback.system.domain.response.ResponsePopup;
import com.appdoggaebi.megaliferootback.system.domain.response.ResponsePopupPage;
import com.appdoggaebi.megaliferootback.system.repository.SyPopupRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PopupService {

    private final SyPopupRepository syPopupRepository;

    /**
     * 팝업 전체 목록 조회
     */
    public List<SyPOPUP> findAll() {
        return syPopupRepository.findAllByOrderByNseqnoDesc();
    }

    /**
     * 사용중인 팝업 목록 조회
     */
    public List<SyPOPUP> findActivePopups() {
        return syPopupRepository.findByUseynOrderByNoSortAsc("Y");
    }

    /**
     * 팝업 상세 조회
     */
    public Optional<SyPOPUP> findById(Long nseqno) {
        return syPopupRepository.findById(nseqno);
    }

    /**
     * 팝업 등록
     */
    @Transactional
    public SyPOPUP createPopup(SyPOPUP popup) {
        return syPopupRepository.save(popup);
    }

    /**
     * 팝업 수정
     */
    @Transactional
    public SyPOPUP updatePopup(SyPOPUP popup) {
        return syPopupRepository.save(popup);
    }

    /**
     * 팝업 삭제
     */
    @Transactional
    public void deletePopup(Long nseqno) {
        syPopupRepository.deleteById(nseqno);
    }

    // ========== Response Methods ==========

    /**
     * 팝업 전체 목록 조회 - Response
     */
    public ResponsePopupPage findAllResponse() {
        ResponsePopupPage response = new ResponsePopupPage();
        try {
            List<SyPOPUP> popups = findAll();
            List<DtoPopup> dtoList = popups.stream()
                    .map(DtoPopup::new)
                    .collect(Collectors.toList());
            response.setResult(true);
            response.setMessage("팝업 목록 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("팝업 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("팝업 목록 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 사용중인 팝업 목록 조회 - Response
     */
    public ResponsePopupPage findActivePopupsResponse() {
        ResponsePopupPage response = new ResponsePopupPage();
        try {
            List<SyPOPUP> popups = findActivePopups();
            List<DtoPopup> dtoList = popups.stream()
                    .map(DtoPopup::new)
                    .collect(Collectors.toList());
            response.setResult(true);
            response.setMessage("활성 팝업 목록 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("활성 팝업 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("활성 팝업 목록 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 팝업 등록 - Response
     */
    @Transactional
    public ResponsePopup createPopupResponse(SyPOPUP popup) {
        ResponsePopup response = new ResponsePopup();
        try {
            SyPOPUP saved = createPopup(popup);
            response.setResult(true);
            response.setMessage("팝업 등록 성공");
            response.setContent(new DtoPopup(saved));
        } catch (Exception e) {
            log.error("팝업 등록 실패", e);
            response.setResult(false);
            response.setMessage("팝업 등록 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 팝업 수정 - Response
     */
    @Transactional
    public ResponsePopup updatePopupResponse(Long id, SyPOPUP popup) {
        ResponsePopup response = new ResponsePopup();
        try {
            Optional<SyPOPUP> existing = findById(id);
            if (existing.isPresent()) {
                SyPOPUP updated = updatePopup(popup);
                response.setResult(true);
                response.setMessage("팝업 수정 성공");
                response.setContent(new DtoPopup(updated));
            } else {
                response.setResult(false);
                response.setMessage("팝업을 찾을 수 없습니다. id: " + id);
            }
        } catch (Exception e) {
            log.error("팝업 수정 실패", e);
            response.setResult(false);
            response.setMessage("팝업 수정 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 팝업 삭제 - Response
     */
    @Transactional
    public ResponsePopup deletePopupResponse(Long id) {
        ResponsePopup response = new ResponsePopup();
        try {
            Optional<SyPOPUP> existing = findById(id);
            if (existing.isPresent()) {
                deletePopup(id);
                response.setResult(true);
                response.setMessage("팝업 삭제 성공");
            } else {
                response.setResult(false);
                response.setMessage("팝업을 찾을 수 없습니다. id: " + id);
            }
        } catch (Exception e) {
            log.error("팝업 삭제 실패", e);
            response.setResult(false);
            response.setMessage("팝업 삭제 실패: " + e.getMessage());
        }
        return response;
    }
}
