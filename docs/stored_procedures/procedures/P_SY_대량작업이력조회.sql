
CREATE proc [dbo].[P_SY_대량작업이력조회]
@작업일자        varchar(8) = '',
@작업완료여부    varchar(1) = ''

as
   set nocount on;

	 select a.일련번호, 프로시져명, 작업사원코드, 작업명칭, 작업완료여부
	        , case when isnull(작업완료여부,'') <> 'Y' then 'red' else '' end as 완료색상,
	        convert(varchar(20),a.시작일시,120) as 시작일시,  convert(varchar(20),a.종료일시,120) as 종료일시,
			datediff(MI , a.시작일시,a.종료일시)  소요시간
			, b.사원명, b.소속조직명,업무부문
	  from SY_대량작업이력 a(nolock)
	   left outer join 사원마스터v b(nolock) on a.작업사원코드 = b.사원코드
	 where convert(varchar(8), 시작일시,112) = @작업일자
	  and 작업완료여부 like isnull(@작업완료여부,'')+'%'
	  order by a.일련번호  desc
	   