
-- =============================================
-- Author:	임준용
-- Create date: 2018-04-17
-- Description:	모바일 - 자동차 비교견적 상세조회

-- exec P_M자동차_비교견적_조회_상세 'RS','54우2569','20180426','39'
-- =============================================
CREATE PROCEDURE [dbo].[P_M자동차_비교견적_조회_상세]
(
    @구분          VARCHAR(20) = ''
    ,@차량번호     VARCHAR(50) = ''
    ,@비교견적일자 VARCHAR(10) = ''
    ,@비교견적번호 VARCHAR(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE
        @N비교견적번호 NUMERIC(18,0)

    SET @N비교견적번호 = CASE WHEN @비교견적번호 = '' THEN -1 ELSE @비교견적번호 END

    -- 기본정보
    IF @구분 IN('INFO','DAMBO')
    BEGIN
        SELECT  A.보험종목명,A.피보험자명
                ,LEFT(A.피보험자번호,7)+'*******' AS 피보험자번호
                ,A.보험시작일자,A.보험종료일자,A.차량번호,A.비교견적일자,A.비교견적번호
                ,A.차량코드,A.연식,A.차량명,A.연령한정명
                ,A.운전자한정명,A.대인2명,A.대물배상명
                ,'('+A.자손자상구분+') '+A.자손자상명 AS 자손자상명
                ,A.무보험차명,A.자차손해명,A.물적할증명,A.마일리지할인명,A.연간주행거리명
                ,A.긴급출동명,A.현재주행거리
                
                ,A.수금사원명
                ,A.수금사원본부명+' - '+A.수금사원지점명 as 수금사원조직
                ,CASE LEN(B.전화번호)
                    WHEN 9 THEN LEFT(B.전화번호, 2)+'-'+SUBSTRING(B.전화번호, 3, 3)+'-'+RIGHT(B.전화번호, 4) -- 99-999-9999
                    WHEN 10 THEN
                        CASE WHEN LEFT(B.전화번호, 2) = '02' -- 지역번호 02 인 경우
                            THEN LEFT(B.전화번호, 2)+'-'+SUBSTRING(B.전화번호, 3, 4)+'-'+RIGHT(B.전화번호, 4) -- 99-9999-9999
                            ELSE LEFT(B.전화번호, 3)+'-'+SUBSTRING(B.전화번호, 4, 3)+'-'+RIGHT(B.전화번호, 4) -- 999-999-9999
                        END 
                    WHEN 11 THEN LEFT(B.전화번호, 3)+'-'+SUBSTRING(B.전화번호, 4, 4)+'-'+RIGHT(B.전화번호, 4) -- 999-9999-9999
                    ELSE B.전화번호
                END AS 수금사원전화번호
                ,B.휴대폰1+'-'+B.휴대폰2+'-'+B.휴대폰3 AS 수금사원휴대전화
        FROM    자동차_비교견적_V AS A (NOLOCK)
        INNER JOIN
                사원마스터V AS B (NOLOCK)
        ON      A.수금사원코드 = B.사원코드
        WHERE   차량번호 = @차량번호
        AND     비교견적일자 = @비교견적일자
        AND     비교견적번호 = @비교견적번호
    END

    -- 비교견적결과
    IF @구분 = 'RS'
    BEGIN
        SELECT  
                A.보험사코드
                ,B.NM_CODE AS 보험사명
                ,A.총보험료,A.대인1,A.대인2,A.대물배상,A.자손
                ,A.무보험차,A.자차손해,A.긴급출동
        FROM    자동차비교견적_결과 A (NOLOCK)
        LEFT OUTER JOIN
                SY_HRCODE as B (nolock)
        ON      A.보험사코드 = B.CD_CODE
        AND     B.CL_CODE = 'IS01' -- 손보사
        WHERE   A.차량번호 = @차량번호
        AND     A.비교견적일자 = @비교견적일자
        AND     A.비교견적번호 = @비교견적번호
        ORDER BY 총보험료
    END
END
