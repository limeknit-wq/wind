
-- =============================================
-- Author:	임준용
-- Create date: 2018-04-19
-- Description:	모바일 - 사원정보조회

-- EXEC P_M사원정보_조회 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_M사원정보_조회]
(
    @사원코드 VARCHAR(20) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

    SELECT  DISTINCT
            A.사원코드         AS emp_code
            ,A.사원명          AS emp_name
            ,A.점포코드        AS org_code
            ,A.점포명          AS org_name
            ,A.권한코드        AS auth_code
            ,A.권한명          AS auth_name
            ,A.조직권한코드    AS org_auth_code
            ,A.조직권한명      AS org_auth_name
            ,A.조직권한레벨    AS org_auth_level
            ,A.직책코드        AS emp_level_code
            ,A.직책            AS emp_level
            ,A.재직여부        AS emp_start_gbn
            ,A.퇴직여부        AS emp_end_gbn
            ,A.사업단          AS bonbu
            ,A.사업단명        AS bonbu_name
            ,A.본부            AS jisa
            ,A.본부명          AS jisa_name
            ,A.지점            AS jijum
            ,A.지점명          AS jijum_name
            ,A.센터            AS center
            ,A.센터명          AS center_name
            ,A.팀              AS team
            ,A.팀명            AS team_name
            ,A.직상점포        AS top_down
            ,A.휴대폰          AS tel_no
    INTO    #TMP_사원
    FROM    사원마스터V AS A (NOLOCK)
    INNER JOIN
            SY_SYSUSER  AS B (nolock)
    ON      A.사원코드 = B.NO_EMP
    INNER JOIN
            SY_HRCODE AS C (NOLOCK)
    ON  	C.CL_CODE = 'HU202' -- 재직구분
    AND     C.CD_CODE IN('001','100') -- 위촉,재직
    WHERE   A.사원코드  = @사원코드
    AND     B.yn_use = 'T' -- 사용여부
    AND     B.yn_one='T' -- 대표권한

    IF (SELECT COUNT(*) FROM #TMP_사원) <= 0
    BEGIN
        RAISERROR('사원정보가 잘못되었습니다.',16, 1, '', '', '')
        RETURN
    END

    SELECT * FROM #TMP_사원
END
