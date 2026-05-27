

-- =============================================
-- Author: 임준용
-- Create date: 2021-05-12
-- Description: 전자서명 본인증증, KCB 요청전문 로그

-- select * from 전자서명_KCB_LOG_REQ
-- select * from 전자서명_KCB_LOG_RES

-- select *from 전자서명

-- select *from 전자서명_동의내역
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_동의내역_백업_20211104]
(
    @구분                   VARCHAR(10) = ''
    ,@TX_SEQ_NO             VARCHAR(25) = '' -- KCB본인인증 일련번호
    ,@사원코드              VARCHAR(15) = ''
    ,@동의구분              VARCHAR(30) = ''
    ,@전자서명_파일_BASE64  VARCHAR(MAX) = ''
    ,@등록자                VARCHAR(15) = ''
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
    SET @S기위촉자처리가능종료일자 = '20210828'

    -- 1. 본인인증 완료 후 기초데이터 생성 시작 ---------------------------------------
    IF @구분 = 'FIRST'
    BEGIN
        IF EXISTS(SELECT 'X' FROM 전자서명_동의내역 (NOLOCK) WHERE TX_SEQ_NO = @TX_SEQ_NO)
        BEGIN
            RAISERROR('인증정보가 잘못되었습니다, 다시 인증해주세요.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        -- 안증정보 설정
        SELECT  @S인증구분 = FORM_TYPE
                ,@S인증고객명 = RSLT_NAME
                ,@S인증전화번호 = (CASE WHEN FORM_TYPE = 'SMS' THEN TEL_NO ELSE '1' END)
                ,@S인증성별 = CASE RSLT_SEX_CD
                                  WHEN 'M' THEN '남'
                                  WHEN 'F' THEN '여'
                                  ELSE ''
                              END --  M:남,F:여
                ,@S인증생년월일 = RSLT_BIRTHDAY
        FROM    전자서명_KCB_LOG_RES (NOLOCK)
        WHERE   TX_SEQ_NO  = @TX_SEQ_NO

        -- 사원정보 설정
        SET @S사원코드 = ''
        SELECT  @S사원코드 = 사원코드
                ,@S사업단코드 = 사업단
                ,@S문서구분 = (CASE WHEN 직급코드_NEW IN ('D00','D01') THEN '관리자' ELSE 'FC' END) -- 지점장 직급....D00:지점장, D01:지점장(A)
        FROM    사원마스터V (NOLOCK)
        WHERE   REPLACE(사원명,' ','') LIKE '%' + REPLACE(@S인증고객명,' ','') + '%' -- 사원명에 1,2등 숫자가 있을 수 있음
        AND     REPLACE(LEFT(주민번호,6),' ','') = REPLACE(RIGHT(@S인증생년월일,6),' ','') -- KCB자료는 YYYYMMDD 형식
        AND     (CASE WHEN @S인증구분 = 'SMS' THEN 휴대폰 ELSE '1' END) = @S인증전화번호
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
        AND     재직구분 IN('100','102','001','003')





        -- 임시 오픈후 삭제
        if @S인증고객명 in( '임준용' ,'김인철','손혜진')
        begin
            -- 안증정보 설정
            SELECT  @S인증구분 = FORM_TYPE
                    ,@S인증고객명 = RSLT_NAME
                    ,@S인증전화번호 = (CASE WHEN FORM_TYPE = 'SMS' THEN TEL_NO ELSE '1' END)
                    ,@S인증성별 = CASE RSLT_SEX_CD
                                      WHEN 'M' THEN '남'
                                      WHEN 'F' THEN '여'
                                      ELSE ''
                                  END --  M:남,F:여
                    ,@S인증생년월일 = RSLT_BIRTHDAY
            FROM    전자서명_KCB_LOG_RES (NOLOCK)
            WHERE   TX_SEQ_NO  = '210714112214KC593710'

            SET @S사원코드 = ''
            SELECT  @S사원코드 = 사원코드
                    ,@S사업단코드 = 사업단
                    ,@S문서구분 = (CASE WHEN 직급코드_NEW IN ('D00','D01') THEN '관리자' ELSE 'FC' END) -- 지점장 직급....D00:지점장, D01:지점장(A)
            FROM    사원마스터V (NOLOCK)
            WHERE   REPLACE(사원명,' ','') LIKE '%' + REPLACE(@S인증고객명,' ','') + '%' -- 사원명에 1,2등 숫자가 있을 수 있음
            AND     REPLACE(LEFT(주민번호,6),' ','') = REPLACE(RIGHT(@S인증생년월일,6),' ','') -- KCB자료는 YYYYMMDD 형식
            AND     (CASE WHEN @S인증구분 = 'SMS' THEN 휴대폰 ELSE '1' END) = @S인증전화번호
        END










        IF @S사원코드 = ''
        BEGIN
            RAISERROR('메가넷에 일차하는 정보가 없습니다, 관리자에게 문의하세요.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        -- 기위촉자(후보자아님)는 @S기위촉자처리가능종료일자 까지만 진행가능
        /* 2021-09-23 변경, 관리자는 다시 서명가능하도록 수정요청
        IF  @S현재일자 >= @S기위촉자처리가능종료일자
                AND NOT EXISTS(SELECT 'X' FROM 사원마스터V (NOLOCK) WHERE 직책코드_new = '00091' AND 사원코드 = @S사원코드)
        BEGIN
            RAISERROR('후보자만 서명 가능합니다.',16, 1, '', '', '')
            RETURN
        END
        */

        -- 신규등록 시 기등록 데이터 확인되는 경우, 최종페이지로 이동
        IF EXISTS(
            SELECT  'X'
            FROM    전자서명 AS A (NOLOCK)
            WHERE   A.사원코드 = @S사원코드
            AND     A.사업단코드 = @S사업단코드
        ) BEGIN
            -- 등록된 사원코드 및 문서정보 리턴
            SELECT  @S사원코드 AS 사원코드
                    ,@S문서구분 AS 문서구분
                    ,@S사업단코드 AS 사업단코드
                    ,'[FIRST] 이미 서명완료된 사원입니다.' AS 결과메세지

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

        

        -- 임시, 테스트용
        if @S사원코드 = 'M000008'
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

        IF  @S현재일자 >= @S기위촉자처리가능종료일자
                AND @S직급구분 = 'FC'
                AND NOT EXISTS(SELECT 'X' FROM 사원마스터V (NOLOCK) WHERE 직책코드_new = '00091' AND 사원코드 = @S사원코드)
        BEGIN
            RAISERROR('후보자만 서명 가능합니다.',16, 1, '', '', '')
            RETURN
        END

        INSERT INTO 전자서명_동의내역(
            TX_SEQ_NO,사원코드,사업단코드,문서구분,문서직급,본인인증구분,성명
            ,생년월일,성별,진행상태,지점장사원코드,등록자
        )
        VALUES(
            @TX_SEQ_NO,@S사원코드,@S사업단코드,@S문서구분,@S직급구분,@S인증구분,@S인증고객명
            ,@S인증생년월일,@S인증성별,'본인인증',@S지점장사원코드,@S사원코드
        )

        -- 휴대폰인증인 경우, 인증한 휴대폰번호 설정
        UPDATE  A
        SET     A.휴대전화번호 = @S인증전화번호
        FROM    전자서명_동의내역 AS A
        WHERE   TX_SEQ_NO = @TX_SEQ_NO
        AND     사원코드 = @S사원코드
        AND     본인인증구분 = 'SMS'

        -- 등록된 사원코드 및 문서정보 리턴
        SELECT  @S사원코드 AS 사원코드
                ,@S문서구분 AS 문서구분
                ,@S사업단코드 AS 사업단코드
                ,'' AS 결과메세지

        RETURN
    END -- END OF IF
    -- 1. 본인인증 완료 후 기초데이터 생성 종료 ---------------------------------------

    IF @구분 <> 'PDF' AND EXISTS(SELECT 'X' FROM 전자서명_동의내역 (NOLOCK) WHERE 사원코드 = @사원코드 AND TX_SEQ_NO = @TX_SEQ_NO AND 진행상태 IN('전자서명완료','계약서발행'))
    BEGIN
        RAISERROR('만료된 인증정보입니다, 본인인증을 다시 진행해주세요.',16, 1, '', '', '')
        RETURN
    END -- END OF IF
       
    IF @구분 <> 'PDF' AND EXISTS(
        SELECT  'X'
        FROM    전자서명 AS A (NOLOCK)
        INNER JOIN
                사원마스터V AS B (NOLOCK)
        ON      A.사원코드 = B.사원코드
        AND     A.사업단코드 = B.사업단
        WHERE   A.사원코드 = @사원코드
    ) BEGIN
        RAISERROR('이미 서명완료된 사원입니다.',16, 1, '', '', '')
        RETURN
    END -- END OF IF

    -- 2. 동의에 따른 진행상태 시작 ---------------------------------------
    IF @구분 = 'ACC'
    BEGIN
        -- 공통 : 금소법_1차, 금소법_2차
        -- 메가리치 : 서약서,리치_서약서,리치_영업규정_1차,리치_영업규정_2차,리치_영업규정_3차,리치_영업규정_4차,리치_예치금_1차,리치_예치금_2차

        -- 2021-07-01 기준변경
        -- 1.일반_위촉계약서
        -- 2.일반_이행계약서
        -- 3.일반_금소법
        -- 4.일반_윤리준법
        -- 5.일반_보안서역서
        -- 6.일반_고객자금운용
        -- 7.일반_영업규정숙지
        -- 8.일반_개인정보수집이용_1차
        -- 9.일반_개인정보수집이용_2차
        -- 10.일반_개인정보수집이용_3차
        -- 11.일반_개인정보수집이용_4차
        -- 12.일반_모집경력수집_1차
        -- 13.일반_모집경력수집_2차 -- 일반,최종진행상태
        -- 14.일반_모집경력수집_3차 -- 메가리치인 경우 해당 상태까지 사용

        -- 관리자 -----------------
        -- 1.관리자_금소법_1차
        -- 2.관리자_금소법_2차 -- 관리자,최종진행상태
        
        -- 메가리치 --------------------
        -- 1.리치_서약서
        -- 2.리치_영업규정_1차
        -- 3.리치_영업규정_2차
        -- 4.리치_영업규정_3차
        -- 5.리치_영업규정_4차
        -- 6.리치_예치금_1차 -- 리치,최종진행상태
        -- 7.리치_예치금_2차

        UPDATE  A
        SET     A.진행상태 = @동의구분
                ,A.수정자 = @등록자
                ,A.수정일자 = GETDATE()
        FROM    전자서명_동의내역 AS A
        WHERE   TX_SEQ_NO = @TX_SEQ_NO
        AND     사원코드 = @사원코드
        /*
        AND     @동의구분 IN(
            '금소법_1차','금소법_2차'
            ,'서약서','리치_서약서','리치_영업규정_1차','리치_영업규정_2차','리치_영업규정_3차','리치_영업규정_4차'
            ,'리치_예치금_1차','리치_예치금_2차'
        )
        */
        AND     @동의구분 IN(
            '일반_위촉계약서','일반_이행계약서','일반_금소법','일반_윤리준법','일반_보안서역서','일반_고객자금운용','일반_영업규정숙지'
            ,'일반_개인정보수집이용_1차','일반_개인정보수집이용_2차','일반_개인정보수집이용_3차','일반_개인정보수집이용_4차','일반_모집경력수집_1차','일반_모집경력수집_2차','일반_모집경력수집_3차'

            ,'관리자_금소법_1차','관리자_금소법_2차'

            ,'리치_서약서','리치_영업규정_1차','리치_영업규정_2차','리치_영업규정_3차','리치_영업규정_4차','리치_예치금_1차','리치_예치금_2차'
        )

        IF @@ROWCOUNT <= 0
        BEGIN
            RAISERROR('등록된 동의사항이 없습니다.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        RETURN
    END -- END OF IF
    -- 2. 동의에 따른 진행상태 종료 ---------------------------------------

    -- 3. 최종동의 진행상태 시작 ------------------------------------------
    IF @구분 = 'ACCF'
    BEGIN
        UPDATE  A
        SET     A.진행상태 = '최종동의'
                ,A.수정자 = @등록자
                ,A.수정일자 = GETDATE()
        FROM    전자서명_동의내역 AS A
        WHERE   TX_SEQ_NO = @TX_SEQ_NO
        AND     사원코드 = @사원코드
        AND     진행상태 in('일반_모집경력수집_2차','관리자_금소법_2차','리치_예치금_1차')

        IF @@ROWCOUNT <= 0
        BEGIN
            RAISERROR('모든 동의서 작성 후 진행가능합니다.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        RETURN
    END -- END OF IF
    -- 3. 최종동의 진행상태 종료 ------------------------------------------

    -- 4.전자서명 - 서명완료 시작 -----------------------------------------
    IF @구분 = 'SIGN'
    BEGIN
        DECLARE
            @S파일유형 VARCHAR(35)

        -- 파일유형설정
        SET @S파일유형 = CASE
            WHEN @전자서명_파일_BASE64 LIKE '%data:image/png;base64,%' THEN 'data:image/png;base64,'
            WHEN @전자서명_파일_BASE64 LIKE '%data:image/jpg;base64,%' THEN 'data:image/jpg;base64,'
            WHEN @전자서명_파일_BASE64 LIKE '%data:image/jpeg;base64,%' THEN 'data:image/jpeg;base64,'
            WHEN @전자서명_파일_BASE64 LIKE '%data:image/gif;base64,%' THEN 'data:image/gif;base64,'
            ELSE ''
        END
        
        -- HTML용 data url 속성 제거
        SET @전자서명_파일_BASE64 = CASE
            WHEN @전자서명_파일_BASE64 LIKE '%data:image/png;base64,%' THEN REPLACE(@전자서명_파일_BASE64,'data:image/png;base64,','')
            WHEN @전자서명_파일_BASE64 LIKE '%data:image/jpg;base64,%' THEN REPLACE(@전자서명_파일_BASE64,'data:image/jpg;base64,','')
            WHEN @전자서명_파일_BASE64 LIKE '%data:image/jpeg;base64,%' THEN REPLACE(@전자서명_파일_BASE64,'data:image/jpeg;base64,','')
            WHEN @전자서명_파일_BASE64 LIKE '%data:image/gif;base64,%' THEN REPLACE(@전자서명_파일_BASE64,'data:image/gif;base64,','')
            ELSE @전자서명_파일_BASE64
        END

        UPDATE  A
        SET     A.전자서명_파일_BASE64 = @전자서명_파일_BASE64
                ,A.전자서명_파일유형 = @S파일유형
                ,A.전자서명_완료여부 = 'Y'
                ,A.전자서명_등록일시 = GETDATE()
                ,A.진행상태 = '전자서명완료'
                ,A.수정자 = @등록자
                ,A.수정일자 = GETDATE()
        FROM    전자서명_동의내역 AS A
        WHERE   TX_SEQ_NO = @TX_SEQ_NO
        AND     사원코드 = @사원코드
        AND     진행상태 = '최종동의'

        INSERT INTO 전자서명(
            사원코드,사업단코드,지점장사번,본인인증구분,전자서명_등록일자,전자인증_전화번호
            ,전자인증_카드번호,전자서명_생년월일,전자서명_파일_BASE64,전자서명_파일유형,전자서명_완료여부,비고
            ,TX_SEQ_NO,등록사원코드,등록일자
        )
        SELECT  사원코드,사업단코드
                ,지점장사원코드 AS 지점장사번
                ,본인인증구분
                ,CONVERT(VARCHAR(8),전자서명_등록일시,112) AS 전자서명_등록일자
                ,휴대전화번호 AS 전자인증_전화번호
                ,카드번호 AS 전자인증_카드번호
                ,생년월일 AS 전자서명_생년월일
                ,전자서명_파일_BASE64
                ,전자서명_파일유형
                ,전자서명_완료여부
                ,비고
                ,TX_SEQ_NO
                ,@등록자 AS 등록사원코드
                ,GETDATE() AS 등록일자
        FROM    전자서명_동의내역 AS A (NOLOCK)
        WHERE   TX_SEQ_NO = @TX_SEQ_NO
        AND     사원코드 = @사원코드
        AND     진행상태 = '전자서명완료'

        RETURN
    END -- END OF IF
    -- 4.전자서명 - 서명완료 종료 -----------------------------------------

    -- 2021-08-05 추가
    -- 5.문서 - 최종문서 PDF 시작 -----------------------------------------
    IF @구분 = 'PDF'
    BEGIN
        IF EXISTS(
            SELECT  'X'
            FROM    전자서명_동의내역
            WHERE   TX_SEQ_NO = @TX_SEQ_NO
            AND     사원코드 = @사원코드
            AND     ISNULL(계약서_발행여부,'') = 'Y'
        )
        BEGIN
            RAISERROR('이미 계약서발행이 완료되었습니다.',16, 1, '', '', '')
            RETURN
        END

        UPDATE  A
        SET     A.계약서_발행여부 = 'Y'
                ,A.계약서_발행일시 = GETDATE()
                ,A.진행상태 = '계약서발행'
                ,A.수정자 = @등록자
                ,A.수정일자 = GETDATE()
        FROM    전자서명_동의내역 AS A
        WHERE   TX_SEQ_NO = @TX_SEQ_NO
        AND     사원코드 = @사원코드
        AND     진행상태 = '전자서명완료'

        RETURN
    END -- END OF IF
    -- 5.문서 - 최종문서 PDF 종료 -----------------------------------------
END
