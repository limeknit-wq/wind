/*
-- 삭제계약 통계조회
--  2020.02.13
--  박지영
-- exec [dbo].[P_계약_보유계약삭제관리_통계조회] 'S', '', '', '20200201', '20200213'
-- exec [dbo].[P_계약_보유계약삭제관리_통계조회] 'SD', '20200212', 'ISR205'
-- select * from 계약_보유계약삭제관리
-- select * from 계약마스터
*/

-- 생성
CREATE PROCEDURE [dbo].[P_계약_보유계약삭제관리_통계조회]
(
	@구분		  varchar(10) ='',
	@작업일자     varchar(8)  ='',
	@보험사코드   varchar(10) ='',
	@시작일자	  varchar(8) = '',
	@종료일자	  varchar(8) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'S' --작업이력
	BEGIN
		select 작업일자
			, 보험사코드
			, count(*) as 업로드건수
			, sum( case when 계약삭제여부 ='Y' then 1 else 0 end) as 삭제건수 
			--, (select count(계약삭제여부) from 계약_보유계약삭제관리 B (nolock) where 계약삭제여부 = 'Y' and a.작업일자 = b.작업일자  AND A.보험사코드 = B.보험사코드) as 삭제건수
		from 계약_보유계약삭제관리 A (nolock)
		where 작업일자 BETWEEN @시작일자 AND @종료일자 
		 and a.보험사코드 like @보험사코드+'%'
		group by 작업일자, 보험사코드
		
		order by 작업일자 desc 
	END

	IF @구분 = 'SD' --이력상세
	BEGIN
		select 작업일자, 보험사코드, 증권번호, 계약삭제여부
		from 계약_보유계약삭제관리 (nolock)
		where 작업일자 = @작업일자
		and 보험사코드 = @보험사코드	
	END

end