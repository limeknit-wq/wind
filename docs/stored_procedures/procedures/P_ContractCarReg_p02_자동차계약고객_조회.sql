-- =============================================
-- Author:		오종민
-- Create date: 2016.11.07
-- Description:	자동차 계약상세 조회 (피보험자, 계약자, 추가운전자 정보)
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractCarReg_p02_자동차계약고객_조회](
	@보험사코드	varchar(10)	= ''
	, @증권번호	varchar(20)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select	피보험자, 피보험자_주민번호, 피보험자_휴대폰번호, 피보험자_팩스번호
			, 피보험자_관계, 피보험자_이메일1, 피보험자_이메일2, 피보험자_우편번호, 피보험자_주소1, 피보험자_주소2, 피보험자_전화번호
			, 피보험자_직장우편번호, 피보험자_직장주소, 피보험자_직장전화번호
			, 계약자, 계약자_주민번호, 계약자_휴대폰번호, 계약자_팩스번호
			, 계약자_이메일1, 계약자_이메일2, 계약자_우편번호, 계약자_주소1, 계약자_주소2, 계약자_전화번호
			, 계약자_직장우편번호, 계약자_직장주소, 계약자_직장전화번호
			, 배우자성명, 배우자_주민번호
			, case	when isnull(배우자_주민번호, '') <> ''
					then
						case	when substring(배우자_주민번호, 7, 1) in ('1', '2')
						then
							datediff(year, convert(datetime, '19' + left(배우자_주민번호, 6)), convert(varchar(8), getdate(), 112))
						else
							datediff(year, convert(datetime, '20' + left(배우자_주민번호, 6)), convert(varchar(8), getdate(), 112))
						end
					else
						''
					end as 배우자_나이
			, 최저연령자성명, 최저연령자_주민번호
			, case	when isnull(최저연령자_주민번호, '') <> ''
					then
						case	when substring(최저연령자_주민번호, 7, 1) in ('1', '2')
						then
							datediff(year, convert(datetime, '19' + left(최저연령자_주민번호, 6)), convert(varchar(8), getdate(), 112))
						else
							datediff(year, convert(datetime, '20' + left(최저연령자_주민번호, 6)), convert(varchar(8), getdate(), 112))
						end
					else
						''
					end as 최저연령자_나이
			, 최저연령자_관계
			, 추가자성명, 추가자_주민번호
			, case	when isnull(추가자_주민번호, '') <> ''
					then
						case	when substring(추가자_주민번호, 7, 1) in ('1', '2')
						then
							datediff(year, convert(datetime, '19' + left(추가자_주민번호, 6)), convert(varchar(8), getdate(), 112))
						else
							datediff(year, convert(datetime, '20' + left(추가자_주민번호, 6)), convert(varchar(8), getdate(), 112))
						end
					else
						''
					end as 추가자_나이
			, 추가자_관계
			, 종피운전자성명, 종피운전자주민번호
			, case	when isnull(종피운전자주민번호, '') <> ''
					then
						case	when substring(종피운전자주민번호, 7, 1) in ('1', '2')
						then
							datediff(year, convert(datetime, '19' + left(종피운전자주민번호, 6)), convert(varchar(8), getdate(), 112))
						else
							datediff(year, convert(datetime, '20' + left(종피운전자주민번호, 6)), convert(varchar(8), getdate(), 112))
						end
					else
						''
					end as 종피운전자_나이
	from	계약마스터_자동차 (nolock)
	where	보험사코드	= @보험사코드
	and		증권번호	= @증권번호
END

