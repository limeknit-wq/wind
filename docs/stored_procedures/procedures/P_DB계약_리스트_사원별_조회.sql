
-- =============================================
-- Author:	임준용
-- Create date: 2017.01.09
-- Description: 

-- exec P_DB계약_리스트_사원별_조회 '200001','999912','130001'
-- =============================================

-- 선물신청상태 : F: 미신청, T: 신청, E : 본사신청확인

create PROCEDURE [dbo].[P_DB계약_리스트_사원별_조회]
(
	@시작일자   varchar(10) = ''
    ,@종료일자  varchar(10) = ''
    ,@사원코드  varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    set @시작일자 = left(@시작일자,6)
    set @종료일자 = left(@종료일자,6)

    select  a.일련번호
            ,a.업체코드
            ,hr.NM_CODE  as 업체명
            ,a.접수년월,a.접수회차,a.접수번호
            ,b.사업단명, b.본부명 
            ,isnull(b.지점명,'') as 지점명
            ,b.사원명 as 담당자
            ,a.사번,a.고객명,a.고객연락처,a.고객휴대폰,a.업체지시일
            ,a.업체지시시각,a.희망지역1,a.희망지역2,a.주소,a.사용료
            ,case when a.고객상담유무 = 'T' then a.고객상담유무 else 'F' end as 고객상담유무
            ,a.계약체결건수,a.비고,a.등록사원코드,a.수정사원코드
			,a.선물신청상태, a.선물신청일자, a.처리완료일자
    from    DB계약_리스트 as a (nolock)
    inner join 사원마스터v as b (nolock) on      a.사번 = b.사원코드
	left outer join SY_HRCODE hr(nolock) on a.업체코드 = hr.CD_CODE and hr.CL_CODE = 'BT100' 
    where   접수년월 between @시작일자 and @종료일자
    and     a.사번 = @사원코드
END
