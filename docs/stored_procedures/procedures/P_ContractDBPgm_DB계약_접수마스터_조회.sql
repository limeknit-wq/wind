
-- =============================================
-- Author:		 
-- Create date: 2018.01.08
-- Description:	DB계약 접수마스터 조회
-- =============================================
create PROCEDURE [dbo].[P_ContractDBPgm_DB계약_접수마스터_조회](
	@접수시작년월	varchar(6)	= ''
	, @접수종료년월	varchar(6)	= ''
	, @DB계약명		varchar(80)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select	@접수시작년월	= isnull(@접수시작년월, '')
	select	@접수종료년월	= isnull(@접수종료년월, '')
	select	@DB계약명		= isnull(@DB계약명, '')

	select	일련번호, 접수년월, 접수회차, 업체코드, DB계약명, 신청시작일자, 신청종료일자, 비고
	from	DB계약_접수마스터 (nolock)
	where	일련번호 <> 0
	and		case when @접수시작년월	= '' then '1' else 접수년월			end
	>=		case when @접수시작년월	= '' then '1' else @접수시작년월	end

	and		case when @접수종료년월	= '' then '1' else 접수년월			end
	<=		case when @접수종료년월	= '' then '1' else @접수종료년월	end

	and		case when @DB계약명		= '' then '1' else DB계약명			end
	=		case when @DB계약명		= '' then '1' else @DB계약명		end

	order by 접수년월 desc, 접수회차 asc
END
