
-- =============================================
-- Author:	 
-- Create date: 2017.01.09
-- Description: 

-- exec P_DB계약_리스트_조회 '20180122' ,'2' ,'0000003' ,'00000' ,'00000' ,'00000' ,''
--  exec P_DB계약_리스트_조회 '20180122' ,'' ,'0000003' ,'00000' ,'00000' ,'00000' ,''
-- exec P_DB계약_리스트_조회 '202001','','','0000000000','0000000','0000000',''
-- =============================================
CREATE PROCEDURE [dbo].[P_DB계약_리스트_조회]
(
	@시작일자   varchar(10) = ''
    ,@접수회차  varchar(10) = ''
    ,@업체코드  varchar(10) = ''

    ,@본부코드  varchar(15) = ''
    ,@지사코드  varchar(15) = ''
    ,@지점코드  varchar(15) = ''
    ,@팀코드    varchar(15) = ''
    ,@사원코드  varchar(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
        @n시작회차  varchar(3)
        ,@n종료회차 varchar(3)
        ,@n본부코드 varchar(15)
        ,@n지사코드 varchar(15)
        ,@n지점코드 varchar(15)
        ,@n팀코드   varchar(15)

    set @시작일자 = left(@시작일자,6)

    set @n시작회차= case when @접수회차 = '' then '0' else @접수회차 end
    set @n종료회차= case when @접수회차 = '' then '999' else @접수회차 end

    set @n본부코드 = case when @본부코드 = '00000' then '%' else @본부코드 end
    set @n지사코드 = case when @지사코드 = '00000' then '%' else @지사코드 end
    set @n지점코드 = case when @지점코드 = '00000' then '%' else @지점코드 end
    set @n팀코드 = case when @팀코드 = '00000' then '%' else @팀코드 end
    
    -- 사원코드 입력 시
    if @사원코드 <> ''
    begin
        select  a.일련번호,a.업체코드
                ,hr.NM_CODE as 업체명
                ,a.접수년월,a.접수회차,a.접수번호,b.사업단명, b.본부명
                ,isnull(b.지점명,'') as 지점명
                ,b.사원명 as 담당자
                ,a.사번,a.고객명,a.고객연락처,a.고객휴대폰,a.업체지시일
                ,a.업체지시시각,a.희망지역1,a.희망지역2,a.주소,a.사용료
                ,case when a.고객상담유무 = 'T' then a.고객상담유무 else 'F' end as 고객상담유무
                ,a.계약체결건수,a.비고,a.등록사원코드,a.수정사원코드, a.선물신청상태, a.처리완료일자
        from    DB계약_리스트 as a (nolock)
		left outer join SY_HRCODE hr(nolock) on a.업체코드 = hr.CD_CODE and hr.CL_CODE = 'BT100' 
        left outer join 사원마스터v as b (nolock)  on      a.사번 = b.사원코드
        where   a.접수년월 = @시작일자
        and     a.접수회차 between @n시작회차 and @n종료회차
        and     a.사번 = @사원코드
        and     a.업체코드 like @업체코드 + '%'

        return
    end -- End of if

    select  a.일련번호,a.업체코드
            ,hr.NM_CODE as 업체명
            ,a.접수년월,a.접수회차,a.접수번호,b.사업단명, b.본부명 
            ,isnull(b.지점명,'') as 지점명
            ,b.사원명 as 담당자
            ,a.사번,a.고객명,a.고객연락처,a.고객휴대폰,a.업체지시일
            ,a.업체지시시각,a.희망지역1,a.희망지역2,a.주소,a.사용료
            ,case when a.고객상담유무 = 'T' then a.고객상담유무 else 'F' end as 고객상담유무
            ,a.계약체결건수,a.비고,a.등록사원코드,a.수정사원코드, a.선물신청상태, a.처리완료일자
    from    DB계약_리스트 as a (nolock)
	left outer join SY_HRCODE hr(nolock) on a.업체코드 = hr.CD_CODE and hr.CL_CODE = 'BT100' 
    left outer join  사원마스터v as b (nolock) on      a.사번 = b.사원코드	
	inner join F_ORG_TopDown(@본부코드) org on b.직상점포코드 = org.점포코드  
    where   a.접수년월 = @시작일자
    and     a.접수회차 between @n시작회차 and @n종료회차
    and     a.업체코드 like @업체코드 + '%' 
END
