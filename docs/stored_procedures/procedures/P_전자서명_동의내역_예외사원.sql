
-- =============================================
-- Author: 임준용
-- Create date: 2021-05-12
-- Description: 전자서명 본인증증, KCB 요청전문 로그
-- 인증로직 변경 시  P_전자서명_동의내역 확인필요

-- select * from 전자서명_KCB_LOG_REQ
-- select * from 전자서명_KCB_LOG_RES

-- select *from 전자서명

-- SELECT * FROM 전자서명_동의내역 WHERE 사원코드 = 'M010058'
-- SELECT * FROM 전자서명 WHERE 사원코드 = 'M010058'
/*
--  SELECT * FROM 전자서명_동의내역 WHERE 사원코드 = 'M010058' and 본인인증구분 = 'EXCEP'

begin tran

delete 
FROM 전자서명_동의내역
WHERE 사원코드 = 'M010058'
and 본인인증구분 = 'EXCEP'

-- commit
-- rollback
*/
-- exec P_전자서명_동의내역_예외사원 N'FIRST_EX',N'',N'M000066',N'김정희',N'01054801643'
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_동의내역_예외사원]
(
    @구분          VARCHAR(10) = ''
    ,@TX_SEQ_NO    VARCHAR(25) = '' -- KCB본인인증 일련번호, 예외사원인 경우 수기생성번호
    ,@사원코드     VARCHAR(15) = ''
    ,@사원명       VARCHAR(50) = ''
    ,@휴대전화번호 VARCHAR(30) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S인증구분        VARCHAR(10) -- 전문구분[SMS]
        ,@S인증고객명     VARCHAR(50) -- 본인인증된 성명
        ,@S인증전화번호   VARCHAR(20) -- SMS인증 시 인증된 전화번호
        ,@S인증성별       VARCHAR(2) -- 본인인증된 성별
        ,@S인증생년월일   VARCHAR(10) --본인인증된 생년월일 
        
        ,@S사원코드       VARCHAR(15)
        ,@S사업단코드     VARCHAR(15)
        ,@S문서구분       VARCHAR(20)
        ,@S지점장사원코드 VARCHAR(15) -- FC인 경우 지점장 정보 필요
        ,@S현재일자       VARCHAR(8)
        ,@S직급구분       VARCHAR(30)
        ,@S기위촉자처리가능종료일자 VARCHAR(8) -- 기위촉자 전자서명가능 종료일자

    SET @S인증구분 = ''
    SET @S인증고객명 = ''
    SET @S인증전화번호 = ''
    SET @S인증성별 = ''
    SET @S인증생년월일 = ''
    
    SET @S사원코드 = ''
    SET @S사업단코드 = ''
    SET @S문서구분 = ''
    SET @S지점장사원코드 = ''
    SET @S현재일자 = CONVERT(VARCHAR(8),GETDATE(),112)
    SET @S직급구분 = ''
    -- SET @S기위촉자처리가능종료일자 = '20210828'

    -- 1. 본인인증 완료 후 기초데이터 생성 시작 ---------------------------------------
    
    -- 예외사원(직접처리사원)
    IF @구분 = 'FIRST_EX'
    BEGIN
        IF EXISTS(SELECT 'X' FROM 전자서명_동의내역 (NOLOCK) WHERE TX_SEQ_NO = @TX_SEQ_NO)
        BEGIN
            RAISERROR('인증정보가 잘못되었습니다, 다시 인증해주세요.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        -- 안증정보 설정
        SET @S인증구분 = 'EXCEP'
        SET @S인증고객명 = ISNULL(@사원명,'')
        SET @S인증전화번호 = ISNULL(@휴대전화번호,'')
        SET @S인증성별 = ''
        SET @S인증생년월일 = ''

        -- 사원정보 설정
        SET @S사원코드 = ''
        SELECT  @S사원코드 = A.사원코드
                ,@S사업단코드 = A.사업단코드
                ,@S문서구분 = (CASE WHEN B.직급코드_NEW IN ('D00','D01') THEN '관리자' ELSE 'FC' END) -- 지점장 직급....D00:지점장, D01:지점장(A)
                ,@S인증생년월일 = ISNULL(B.실제생일,'')
        FROM    전자서명_본인인증예외대상 AS A (NOLOCK)
        INNER JOIN
                사원마스터V AS B (NOLOCK)
        ON      A.사원코드 = B.사원코드
        WHERE   A.사원코드 = @사원코드
        AND     B.사원명 = @S인증고객명
        AND     B.휴대폰 = @S인증전화번호
        /*
        재직구분	재직구분명
        -----------------------
        002	해촉
        100	재직
        001	위촉
        101	퇴직
        003	후보자
        102	후보자
        */
        AND     B.재직구분 IN('100','102','001','003')

        IF @S사원코드 = ''
        BEGIN
            RAISERROR('메가넷에 일치하는 정보가 없거나 퇴직/해촉된 대상자입니다, 관리자에게 문의하세요.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        -- 신규등록 시 기등록 데이터 확인되는 경우, 최종페이지로 이동
        IF EXISTS(
            SELECT  'X'
            FROM    전자서명 AS A (NOLOCK)
            WHERE   A.사원코드 = @S사원코드
            AND     A.사업단코드 = @S사업단코드
        ) BEGIN
            -- 전문형식이 아니기에 RAISERROR 메세지로 처리가능
            -- 등록된 사원코드 및 문서정보 리턴
            -- SELECT  '' AS TX_SEQ_NO
            --         ,@S사원코드 AS 사원코드
            --         ,@S문서구분 AS 문서구분
            --         ,@S사업단코드 AS 사업단코드
            --         ,'[FIRST] 이미 서명완료된 사원입니다.' AS 결과메세지

            RAISERROR('이미 서명완료된 사원입니다.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        -- 지점장코드 설정
        SET @S지점장사원코드 = ''
        SELECT  @S지점장사원코드 = ISNULL(B.협회등록지점장코드,'')
        FROM    사원마스터V AS A (NOLOCK)
        INNER JOIN
                점포마스터 AS B (NOLOCK)
        -- ON      A.소속지점협회코드 = B.협회지점번호 -- 소속이 없는 데이터(기위촉자)가 있기에 점포코드로 처리
        ON      A.지점 = B.점포코드 -- 2021-08-17 변경
        AND     B.폐쇄일자 = '99991231' -- 운영중인 조직
        WHERE   A.사원코드 = @S사원코드

        -- 사업단스탭의 소속이 사업단 직속으로 설정되기에 소속점포코드로 한번 더 찾아야함
        IF @S지점장사원코드 = ''
        BEGIN
            SELECT  @S지점장사원코드 = ISNULL(B.협회등록지점장코드,'')
            FROM    사원마스터V AS A (NOLOCK)
            INNER JOIN
                    점포마스터 AS B (NOLOCK)
            ON      A.소속지점협회코드 = B.협회지점번호
            AND     B.폐쇄일자 = '99991231' -- 운영중인 조직
            WHERE   A.사원코드 = @S사원코드
        END -- END OF IF

        -- 직급별 처리 ----------------------------------
        -- 사업단장
        IF EXISTS(
            SELECT 'X'
            FROM    사원마스터V AS A (NOLOCK)
            WHERE   A.사원코드 = @S사원코드
            AND     A.직급코드_new IN('B00','A00') -- [사업단장,데표이사] ,공용코드 : IS10
        )
        BEGIN
            SET @S직급구분 = '사업단장'
        END -- END OF IF

        -- 협회등록지점장인 경우
        IF @S직급구분 <> '사업단장' AND EXISTS(
            SELECT  'X'
            FROM    점포마스터V (NOLOCK)
            WHERE   폐쇄일자 = '99991231'
            AND     ISNULL(협회등록지점장코드,'') =  @S사원코드
        )
        BEGIN
            SET @S직급구분 = '협회등록지점장'
            SET @S문서구분 = '관리자'

            -- 협회지점장의 상위 = 사업단대표=사업단장
            SELECT  @S지점장사원코드 = 사원코드
            FROM    사원마스터V (NOLOCK)
            WHERE   사업단 = @S사업단코드
            AND     직급코드_new IN('B00','A00') -- [사업단장,데표이사]
        END -- END OF IF

        SET @S직급구분 = (CASE WHEN @S직급구분 = '' THEN 'FC' ELSE @S직급구분 END)






        -- 임시, 테스트용, 이민희과장,조하나팀장
        if @S사원코드 in('M000008','M000298','M000030')
        begin
            set @S직급구분 = '사업단장'
            set @S지점장사원코드 = 'M210001'
        end






        IF @S문서구분 = 'FC' AND @S직급구분 <> '사업단장' AND @S지점장사원코드 = ''
        BEGIN
            RAISERROR('메가넷에 설정된 지점장정보가 없습니다, 관리자에게 문의하세요.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        IF @S문서구분 = 'FC' AND @S직급구분 <> '사업단장'
            AND NOT EXISTS(
                SELECT  'X'
                FROM    전자서명 (NOLOCK)
                WHERE   사원코드 = @S지점장사원코드
                AND     사업단코드 = @S사업단코드
                AND     전자서명_완료여부 = 'Y'
        ) BEGIN
            RAISERROR('메가넷에 설정된 지점장 서명정보가 없습니다, 관리자에게 문의하세요.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        -- TX_SEQ_NO 직접생성, 기존 KCB모듈과 브슷한 형식으로 생성함
        -- 형식 : YYMMDDHH24MISS+'EX'+COUNT(YYMMDDHH24MISS)+1
        -- EX) : 211105181149EX000001
        SET @TX_SEQ_NO = RIGHT(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(30),GETDATE(),120),'-',''),':',''),' ',''),12)
        SET @TX_SEQ_NO = @TX_SEQ_NO + 'EX' + RIGHT('000000'+CONVERT(VARCHAR(6),ISNULL((
                                                SELECT  COUNT(*)
                                                FROM    전자서명_동의내역 (NOLOCK)
                                                WHERE   LEFT(TX_SEQ_NO,12) = @TX_SEQ_NO
                                             ),0)+1),6)

        INSERT INTO 전자서명_동의내역(
            TX_SEQ_NO,사원코드,사업단코드,문서구분,문서직급,본인인증구분,성명
            ,생년월일,성별,휴대전화번호,진행상태,지점장사원코드,등록자
        )
        VALUES(
            @TX_SEQ_NO,@S사원코드,@S사업단코드,@S문서구분,@S직급구분,@S인증구분,@S인증고객명
            ,@S인증생년월일,@S인증성별,@S인증전화번호,'본인인증',@S지점장사원코드,@S사원코드
        )

        -- 등록된 사원코드 및 문서정보 리턴
        SELECT  @TX_SEQ_NO AS TX_SEQ_NO
                ,@S사원코드 AS 사원코드
                ,@S문서구분 AS 문서구분
                ,@S사업단코드 AS 사업단코드
                ,'' AS 결과메세지

        RETURN
    END -- END OF IF

    -- 1. 본인인증 완료 후 기초데이터 생성 종료 ---------------------------------------
END
