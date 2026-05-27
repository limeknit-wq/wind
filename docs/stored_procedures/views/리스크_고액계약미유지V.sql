

 
-- View 생성..
CREATE VIEW [dbo].[리스크_고액계약미유지V] 
AS
    SELECT  A.기준년월
            , A.보험사코드, A.증권번호
            , A.관련사원코드
            , A.진행상태
            , A.관심계약여부, A.인사유의자여부
            , A.자동추출결과
            , A.자기계약여부
            , A.소멸년월
            , A.패널티
            , A.RMS등급
            , A.사유서파일명, A.사유서경로
            , A.전전월미유지여부, A.전월미유지여부

            , A.등록사원코드, A.등록일자
            , A.수정사원코드, A.수정일자

            , HU.사업단명, HU.사업단, HU.본부명, HU.본부, HU.지점명, HU.지점
            , HU.사원명
            , HU.입사일자, HU.퇴직일자
            , HU.직상점포코드 
            , B.보종코드, B.보종상세, B.원보험료, B.최종납입회차, B.계약자명, B.주피보험자명, B.최종납입월도
            , HR.NM_CODE AS 계약상태명
            , B.수납상태, B.계약일자, B.소멸일자, B.납입주기, B.상품명
            , B.모집_사원명, B.모집사원코드, B.수금_사원명, B.수금사원코드
    FROM    리스크_고액계약미유지 A (NOLOCK)
    LEFT OUTER JOIN 계약마스터V B (NOLOCK)
    ON      A.보험사코드 = B.보험사코드
    AND     A.증권번호 = B.증권번호 
    LEFT OUTER JOIN
            사원마스터V HU (NOLOCK)
    ON      A.관련사원코드 = HU.사원코드
    LEFT OUTER JOIN
            SY_HRCODE HR (NOLOCK)
    ON      A.시점계약상태 = HR.CD_CODE
    AND     HR.CL_CODE = 'IS139'
