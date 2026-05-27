

-- =============================================
-- Author: 임준용
-- Create date: 2021-05-12
-- Description: 전자서명 본인증증, KCB 요청전문 로그

-- select * from 전자서명_KCB_LOG_REQ
-- select * from 전자서명_KCB_LOG_RES

-- select *from 전자서명
-- delete from 전자서명 where 사원코드 = 'M218231'
-- delete from 전자서명 where 사원코드 = 'M218319'

-- select *from 전자서명_동의내역
-- delete from 전자서명_동의내역

-- update a set 진행상태 = '최종동의' from 전자서명_동의내역 as a where TX_SEQ_NO = '210517150458KC838511'
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_동의내역_백업_20210713]
(
    @구분                   VARCHAR(10) = ''
    ,@TX_SEQ_NO             VARCHAR(25) = '' -- KCB본인인증 일련번호
    ,@사원코드              VARCHAR(15) = ''
    ,@동의구분              VARCHAR(20) = ''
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
        if @S인증고객명 in('','')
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
            WHERE   TX_SEQ_NO  = '210513142950KC874862'

            SET @S사원코드 = ''
            SELECT  @S사원코드 = 사원코드
                    ,@S사업단코드 = 사업단
                    ,@S문서구분 = '관리자'
            FROM    사원마스터V (NOLOCK)
            WHERE   REPLACE(사원명,' ','') LIKE '%' + REPLACE(@S인증고객명,' ','') + '%' -- 사원명에 1,2등 숫자가 있을 수 있음
            AND     REPLACE(LEFT(주민번호,6),' ','') = REPLACE(RIGHT(@S인증생년월일,6),' ','') -- KCB자료는 YYYYMMDD 형식
            AND     (CASE WHEN @S인증구분 = 'SMS' THEN 휴대폰 ELSE '1' END) = @S인증전화번호
        end

        if @S인증고객명 = '임준용'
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
            WHERE   TX_SEQ_NO  = '210514172517KC287389'

            SET @S사원코드 = ''
            SELECT  @S사원코드 = 사원코드
                    ,@S사업단코드 = 사업단
                    ,@S문서구분 = (CASE WHEN 직급코드_NEW IN ('D00','D01') THEN '관리자' ELSE 'FC' END) -- 지점장 직급....D00:지점장, D01:지점장(A)
            FROM    사원마스터V (NOLOCK)
            WHERE   REPLACE(사원명,' ','') LIKE '%' + REPLACE(@S인증고객명,' ','') + '%' -- 사원명에 1,2등 숫자가 있을 수 있음
            AND     REPLACE(LEFT(주민번호,6),' ','') = REPLACE(RIGHT(@S인증생년월일,6),' ','') -- KCB자료는 YYYYMMDD 형식
            AND     (CASE WHEN @S인증구분 = 'SMS' THEN 휴대폰 ELSE '1' END) = @S인증전화번호
        end

        IF @S사원코드 = ''
        BEGIN
            RAISERROR('메가넷에 일차하는 정보가 없습니다, 관리자에게 문의하세요.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        -- 지점장코드 설정
        SET @S지점장사원코드 = ''
        SELECT  @S지점장사원코드 = ISNULL(B.협회등록지점장코드,'')
        FROM    사원마스터 AS A (NOLOCK)
        INNER JOIN
                점포마스터 AS B (NOLOCK)
        ON      A.소속지점협회코드 = B.협회지점번호
        AND     B.폐쇄일자 = '99991231' -- 운영중인 조직
        WHERE   A.사원코드 = @S사원코드

        /*
        IF @S문서구분 = 'FC' AND @S지점장사원코드 = ''
        BEGIN
            RAISERROR('메가넷에 설정된 지점장정보가 없습니다, 관리자에게 문의하세요.',16, 1, '', '', '')
            RETURN
        END -- END OF IF

        IF @S문서구분 = 'FC'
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
        */

        INSERT INTO 전자서명_동의내역(
            TX_SEQ_NO,사원코드,사업단코드,문서구분,본인인증구분,성명
            ,생년월일,성별,진행상태,지점장사원코드,등록자
        )
        VALUES(
            @TX_SEQ_NO,@S사원코드,@S사업단코드,@S문서구분,@S인증구분,@S인증고객명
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

        RETURN
    END -- END OF IF
    -- 1. 본인인증 완료 후 기초데이터 생성 종료 ---------------------------------------

    IF EXISTS(SELECT 'X' FROM 전자서명_동의내역 (NOLOCK) WHERE 사원코드 = @사원코드 AND TX_SEQ_NO = @TX_SEQ_NO AND 진행상태 = '전자서명완료')
    BEGIN
        RAISERROR('만료된 인증정보입니다, 본인인증을 다시 진행해주세요.',16, 1, '', '', '')
        RETURN
    END -- END OF IF

    IF EXISTS(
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

        UPDATE  A
        SET     A.진행상태 = @동의구분
                ,A.수정자 = @등록자
                ,A.수정일자 = GETDATE()
        FROM    전자서명_동의내역 AS A
        WHERE   TX_SEQ_NO = @TX_SEQ_NO
        AND     사원코드 = @사원코드
        AND     @동의구분 IN(
            '금소법_1차','금소법_2차'
            ,'서약서','리치_서약서','리치_영업규정_1차','리치_영업규정_2차','리치_영업규정_3차','리치_영업규정_4차'
            ,'리치_예치금_1차','리치_예치금_2차'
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
        AND     진행상태 in('금소법_2차','리치_예치금_1차')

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
    END -- END OF IF
    -- 4.전자서명 - 서명완료 종료 -----------------------------------------
END
