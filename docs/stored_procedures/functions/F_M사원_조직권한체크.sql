-- Type: SQL_SCALAR_FUNCTION

-- =============================================
-- Author:	임준용
-- Create date: 2018-05-03
-- Description:	모바일 - 사원 조직권한체크

-- =============================================
CREATE FUNCTION [dbo].[F_M사원_조직권한체크]
(
    @사원코드 varchar(8)
)
RETURNS varchar(1)
AS
BEGIN
    RETURN
        CASE WHEN EXISTS(
            SELECT 'X'
            FROM 사원마스터V (NOLOCK)
            WHERE 사원코드 = @사원코드
            -- AND 조직권한코드 IN('00','02','04','05','06') -- 본부,지사,지점,팀
            AND 조직권한코드 IN('00','01','02','04','05','06') -- 신메가양식: 사업단,본부,지점,센터,팀
        ) THEN 'Y' ELSE 'N'
        END
END
