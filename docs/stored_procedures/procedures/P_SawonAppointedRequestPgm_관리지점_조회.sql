-- =============================================
-- Author:		오종민
-- Create date: 2018.03.27
-- Description:	<Description,,>
-- 2018.11.26 손혜진 쿼리 변경... 보험사지점상세 테이블에있는 본부,지사 컬럼은 현시점 기준이 아니므로 조건에 포함되면 안됨.. 지점기준임
-- exec P_SawonAppointedRequestPgm_관리지점_조회 '0000011', '', '', '', '00008', 'NM', ''

-- MegaNet 신전산 이관

-- exec P_SawonAppointedRequestPgm_관리지점_조회 NULL,NULL,NULL,NULL,'ISR101','NM',NULL
-- exec P_SawonAppointedRequestPgm_관리지점_조회 NULL,NULL,NULL,NULL,'ISR121','NM',NULL
-- exec P_SawonAppointedRequestPgm_관리지점_조회 '0000000000',N'ISR119',N'NM',NULL
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonAppointedRequestPgm_관리지점_조회](
	@점포코드		varchar(10)		= ''
	--@본부코드		varchar(20)		= ''
	--, @지사코드		varchar(20)		= ''
	--, @지점코드		varchar(20)		= ''
	--, @팀코드		varchar(20)		= ''
	, @보험사코드	varchar(10)		= ''
	, @검색구분		varchar(2)		= ''
	, @검색명		varchar(100)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	--select @본부코드	= isnull(@본부코드, '')
	--select @지사코드	= isnull(@지사코드, '')
	--select @지점코드	= isnull(@지점코드, '')
	--select @팀코드		= isnull(@팀코드, '')
	select @보험사코드	= isnull(@보험사코드, '')
	select @검색구분	= isnull(@검색구분, '')
	select @검색명		= isnull(@검색명, '')

	select	*
	into	#보험사지점
	from	점포_원수사등록지사코드 (nolock)
	where	보험사코드 = @보험사코드

	select	b.사업단 as 본부코드,isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = b.사업단), '') as 본부명
			, b.본부 as 지사코드, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = b.본부), '') as 지사명
			, a.점포코드 as 지점코드, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = b.지점), '') as 지점명
            -- , a.팀 as 팀코드, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = b.팀ㄴ), '') as 팀명
			, a.보험사코드, isnull((select nm_code from sy_hrcode (nolock) where cd_code = a.보험사코드 and cl_code = 'is01'), '') as 보험사명
			, a.등록지사코드 as 관리지점코드, a.관리지점명, '' as 지점장코드, isnull(a.담당총무, '') as 지점장명, isnull(a.비고, '') as 비고
			, '' as 협회번호, '' as 등록일자, '' as 폐점일자, '' as 전화번호, '' as 우편번호, '' as 우편주소, '' as 상세주소
            ,a.보험사지점명
	into	#결과
	from	#보험사지점 a
	inner join (
            select distinct 사업단,본부,지점
			 from	점포마스터v (nolock)
			 where	CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 개설일자 AND 폐쇄일자
			 and	지점 <> ''
    ) b
	on		a.점포코드 = b.지점

	if isnull(@점포코드,'') <> '0000000000'
	begin
		delete from #결과 where 본부코드 <> @점포코드
	end 
	

	select	*
	from	#결과
	where	case when @검색구분 = 'CD' then 관리지점코드
				 when @검색구분 = 'NM' then isnull(지점명, '') 
				 else ''
			end like '%' + @검색명 + '%'

	/*
	select	a.본부코드, isnull((select 본부명 from 본부 (nolock) where 본부코드 = a.본부코드), '') as 본부명
			, a.지사코드, isnull((select 지사명 from 지사 (nolock) where 지사코드 = a.지사코드), '') as 지사명
			, a.지점코드, isnull(jijum.지점명, '') as 지점명
			, a.팀코드, isnull((select 팀명 from 팀 (nolock) where 팀코드 = a.팀코드), '') as 팀명
			, a.보험사코드, isnull((select 보험사명 from 보험사코드 where 보험사코드 = a.보험사코드), '') as 보험사명
			, a.관리지점코드, a.관리지점명, isnull(a.지점장코드, '') as 지점장코드, isnull(a.지점장명, '') as 지점장명, isnull(a.비고, '') as 비고
			, b.협회번호, replace(b.등록일자, '-', '') as 등록일자, replace(b.폐점일자, '-', '') as 폐점일자, b.전화번호, b.우편번호, b.우편주소, b.상세주소
	from	보험사지점상세 as a (nolock)
			left outer join 보험사지점마스터 as b (nolock)
			on a.본부코드 = b.본부코드
			and a.지사코드 = b.지사코드
			and a.지점코드 = b.지점코드

			INNER JOIN 지점 as jijum (nolock)
			on a.지점코드 = jijum.지점코드
			AND CONVERT(VARCHAR(10),GETDATE(),112) BETWEEN jijum.운영시작일자 AND jijum.운영종료일자
	where	a.보험사코드 = @보험사코드
	and		case when @본부코드 = '' then '1' else a.본부코드	end
	=		case when @본부코드 = '' then '1' else @본부코드	end
	/*
	and		case when @지사코드 = '' then '1' else a.지사코드	end
	=		case when @지사코드 = '' then '1' else @지사코드	end

	and		case when @지점코드 = '' then '1' else a.지점코드	end
	=		case when @지점코드	= '' then '1' else @지점코드	end

	and		case when @팀코드	= '' then '1' else a.팀코드		end
	=		case when @팀코드	= '' then '1' else @팀코드		end
	*/

	and		case	when @검색구분 = 'CD'
					then
						a.관리지점코드
					when @검색구분 = 'NM'
					then
						isnull(jijum.지점명, '')
					else
						''
					end
	like	'%' + @검색명 + '%'
	*/
END
