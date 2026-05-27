
-- ==================================================
-- Author:		임준용
-- Create date: 2017-09-26
-- Description:	

-- select top 100 * from 사원사용인정보

-- exec P_FPCodeList_FP코드조회 '0000000909','','박지','B',''
-- exec P_사원사용인정보_상세 '','','','','','신코드'
-- exec P_사원사용인정보_상세 '','','','','',''

-- exec P_사원사용인정보_상세 '','','','','','','F988001999'
-- ==================================================
CREATE PROCEDURE [dbo].[P_FPCodeList_FP코드조회]
    @점포코드	 varchar(10) = ''
    ,@사원코드   varchar(15) = ''
    ,@사원명	 varchar(15) = ''
    ,@신구구분   varchar(15) = '' -- 신코드(B),구코드(A)
    ,@사용인코드 varchar(30) = ''
    ,@보험사코드 varchar(10) = ''
AS
BEGIN
    SET NOCOUNT ON;

    select  a.사원코드,b.사원명, c.NM_CODE 보험사명, a.사용인코드,  a.위촉일자 , a.해촉일자
            ,b.사업단명,  b.본부명, b.지점명 , B.센터명, b.팀명, b.재직구분명
            ,case when A.해촉일자 <= convert(varchar(8), getdate(),112) AND A.해촉일자 <> '' then 'A' else 'B' end 신구구분
    into    #TMP_결과
    from    사원_사용인코드 as a (nolock)
    inner join
            사원마스터v b (nolock)
	on		a.사원코드 = b.사원코드
	inner join
			F_ORG_TopDown(@점포코드) d
	on		b.직상점포코드 = d.점포코드
    inner join
            SY_HRCODE as c (nolock)
    on      a.보험사코드 = c.CD_CODE
	AND		C.CL_CODE = 'IS01'
	WHERE	a.사원코드 like @사원코드 +'%'
	and		b.사원명 like @사원명 + '%'
	and		a.보험사코드 like @보험사코드 + '%'
    order by a.사원코드,c.NM_CODE

    if @사용인코드 <> ''
    begin
        select  사원코드,사원명,보험사명,사용인코드,위촉일자,재직구분명
                ,해촉일자,사업단명, 본부명, 지점명 , 센터명, 팀명
                ,신구구분
        from    #TMP_결과
        where   사용인코드 = @사용인코드
		ORDER BY 해촉일자 DESC

        return
    end
    
    if @신구구분 <> ''
    begin
        select  사원코드,사원명,보험사명,사용인코드,위촉일자,재직구분명
                ,해촉일자,사업단명, 본부명, 지점명 , 센터명, 팀명
                ,신구구분
        from    #TMP_결과
        where   신구구분 = @신구구분
		ORDER BY 해촉일자 DESC

        return
    end

    select  사원코드,사원명,보험사명,사용인코드,위촉일자,재직구분명
            ,해촉일자,사업단명, 본부명, 지점명 , 센터명, 팀명
            ,신구구분
    from    #TMP_결과
	ORDER BY 해촉일자 DESC
END


