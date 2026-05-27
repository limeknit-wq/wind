-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.25
-- Description:	증명서발급및신청_리포트
-- select * from 사원_증명서발급신청 where 일련번호 = '16548'
-- select * from 사원_증명서발급신청 where 증명서종류 = 'C103'

-- exec P_CertificateIssuePgm_증명서발급및신청_리포트 60,'C101'
-- exec P_CertificateIssuePgm_증명서발급및신청_리포트 52,'C102'
-- exec P_CertificateIssuePgm_증명서발급및신청_리포트 67,'C103'
-- exec P_CertificateIssuePgm_증명서발급및신청_리포트 33,'C103'
-- exec P_CertificateIssuePgm_증명서발급및신청_리포트 59,'C105'

-- 2016.11.03 S.H.J 해촉증명서에 금융사고 추가
-- =============================================
CREATE PROCEDURE  [dbo].[P_CertificateIssuePgm_증명서발급및신청_리포트]
@Arg1			AS BIGINT
,@증명서종류	AS NVARCHAR(10) 
	 
AS
BEGIN
	SET NOCOUNT ON;

	if @증명서종류 = 'C101' -- 재직증명서
	begin
		select	substring(HR.NM_CODE, 1, 2) + '증명서'													AS 증명서종류
				, 'KOINS-' + left(CA.문서번호, 6) + '-' + right(CA.문서번호, 4)							AS 발행번호
				, CA.발급대상성명																		AS 성명
				, substring(CA.발급대상주민번호, 1, 6) + '-' + substring(CA.발급대상주민번호, 7, 13)	AS 주민등록번호
				, HM2.지사명 + '.' + HM2.지점명															AS 소속
				, HM2.직책																				AS 신분
				, left(CA.발급대상입사일자, 4) + ' 년 '
					+ substring(CA.발급대상입사일자, 5, 2) + ' 월 '
					+ right(CA.발급대상입사일자, 2) + ' 일 부터 ~ 현재 까지'							AS 재직기간
				, CA.발급수신처																			AS 제출처
				, CA.발급용도																			AS 용도
				, CA.비고																				AS 비고

				, left(convert(varchar(8), getdate(), 112), 4) + ' 년 '
					+ substring(convert(varchar(8), getdate(), 112), 5, 2) + ' 월 '
					+ right(convert(varchar(8), getdate(), 112), 2) + ' 일'								AS 발행일자
		from	사원_증명서발급신청						as CA (nolock)
				left outer join SY_HRCODE				as HR (nolock)	on HR.CL_CODE = 'SY06' and CA.증명서종류 = HR.CD_CODE
				left outer join	사원마스터V				as HM2 (nolock)	on CA.발급대상사번 = HM2.사원코드
				left outer join 사원마스터				as HM3 (nolock) on CA.승인_담당사번 = HM3.사원코드
				left outer join	사원마스터				as HM (nolock)	on CA.신청자사번 = HM.사원코드
		where	CA.일련번호	= @Arg1
	end

	if @증명서종류 = 'C102' -- 해촉증명서
	begin
		select	substring(HR.NM_CODE, 1, 2) + '증명서'													AS 증명서종류
				, 'KOINS-' + left(CA.문서번호, 6) + '-' + right(CA.문서번호, 4)							AS 발행번호
				, CA.발급대상성명																		AS 성명
				, substring(CA.발급대상주민번호, 1, 6) + '-' + substring(CA.발급대상주민번호, 7, 13)	AS 주민등록번호
				, HM2.지사명 + '.' + HM2.지점명															AS 소속
				, HM2.직책																				AS 신분
				, left(CA.발급대상입사일자, 4) + ' 년 '
					+ substring(CA.발급대상입사일자, 5, 2) + ' 월 '
					+ right(CA.발급대상입사일자, 2) + ' 일'												AS 입사일자
				, left(CA.발급대상퇴사일자, 4) + ' 년 '
					+ substring(CA.발급대상퇴사일자, 5, 2) + ' 월 '
					+ right(CA.발급대상퇴사일자, 2) + ' 일'												AS 퇴사일자

				, CA.발급수신처																			AS 제출처
				, CA.발급용도																			AS 용도
				, CA.비고																				AS 비고

				, left(convert(varchar(8), getdate(), 112), 4) + ' 년 '
					+ substring(convert(varchar(8), getdate(), 112), 5, 2) + ' 월 '
					+ right(convert(varchar(8), getdate(), 112), 2) + ' 일'								AS 발행일자
		from	사원_증명서발급신청						as CA (nolock)
				left outer join SY_HRCODE				as HR (nolock)	on HR.CL_CODE = 'SY06' and CA.증명서종류 = HR.CD_CODE
				left outer join	사원마스터V				as HM2 (nolock)	on CA.발급대상사번 = HM2.사원코드
				left outer join 사원마스터				as HM3 (nolock) on CA.승인_담당사번 = HM3.사원코드
				left outer join	사원마스터				as HM (nolock)	on CA.신청자사번 = HM.사원코드
		where	CA.일련번호	= @Arg1
	END

	if @증명서종류 = 'C103' -- 경력증명서
	begin
		select	substring(HR.NM_CODE, 1, 2) + '증명서'													AS 증명서종류
				, 'KOINS-' + left(CA.문서번호, 6) + '-' + right(CA.문서번호, 4)							AS 발행번호
				, CA.발급대상성명																		AS 성명
				, substring(CA.발급대상주민번호, 1, 6) + '-' + substring(CA.발급대상주민번호, 7, 13)	AS 주민등록번호
				, HM2.지사명 + '.' + HM2.지점명															AS 소속
				, HM2.직책																				AS 신분
				, left(CA.발급대상입사일자, 4) + '년 '
					+ substring(CA.발급대상입사일자, 5, 2) + '월 '
					+ right(CA.발급대상입사일자, 2) + '일 부터 ~ '
				    + (case when isnull(CA.발급대상퇴사일자, '') <> ''
							then
								left(CA.발급대상퇴사일자, 4) + '년 '
								+ substring(CA.발급대상퇴사일자, 5, 2) + '월 '
								+ right(CA.발급대상퇴사일자, 2) + '일 까지'
							else
								'현재까지'
							end)																		AS 경력기간
				, CA.발급수신처																			AS 제출처
				, CA.발급용도																			AS 용도
				, CA.비고																				AS 비고

				, isnull(RK.금융사고유무, 'F')															AS 금융사고유무
				, isnull(RK.사고명, '해당사항 없음')													AS 사고사항
				, case
					when isnull(RK.사고발생일,'') = '' then '해당사항 없음'
					else left(RK.사고발생일,4)+'-'+substring(RK.사고발생일,5,2)+'-'+right(RK.사고발생일,2)
					end as 사고발생일
				, case
					when isnull(RK.사고종료일,'') = '' then '해당사항 없음'
					else left(RK.사고종료일,4)+'-'+substring(RK.사고종료일,5,2)+'-'+right(RK.사고종료일,2)
					end as 사고종료일	
				, isnull(RK.제재일, '해당사항 없음')													AS 제재일자
				, isnull(RK.제재명, '해당사항 없음')													AS 제재사항

				, left(convert(varchar(8), getdate(), 112), 4) + ' 년 '
					+ substring(convert(varchar(8), getdate(), 112), 5, 2) + ' 월 '
					+ right(convert(varchar(8), getdate(), 112), 2) + ' 일'								AS 발행일자
		from	사원_증명서발급신청						as CA (nolock)
				left outer join SY_HRCODE				as HR (nolock)	on HR.CL_CODE = 'SY06' and CA.증명서종류 = HR.CD_CODE
				left outer join 리스크_제재이력테이블	as RK (nolock)	on CA.발급대상사번 = RK.제재FP사원코드 and RK.금융사고유무 = 'T'
				left outer join	사원마스터V				as HM2 (nolock)	on CA.발급대상사번 = HM2.사원코드
				left outer join 사원마스터				as HM3 (nolock) on CA.승인_담당사번 = HM3.사원코드
				left outer join	사원마스터				as HM (nolock)	on CA.신청자사번 = HM.사원코드
		where	CA.일련번호	= @Arg1
	end
	 

	if @증명서종류 = 'C105' -- 위촉증명서
	begin
		select	substring(HR.NM_CODE, 1, 2) + '증명서'													AS 증명서종류
				, 'KOINS-' + left(CA.문서번호, 6) + '-' + right(CA.문서번호, 4)							AS 발행번호
				, CA.발급대상성명																		AS 성명
				, substring(CA.발급대상주민번호, 1, 6) + '-' + substring(CA.발급대상주민번호, 7, 13)	AS 주민등록번호
				, HM2.지사명 + '.' + HM2.지점명															AS 소속
				, HM2.직책																				AS 신분
				, left(CA.발급대상입사일자, 4) + ' 년 '
					+ substring(CA.발급대상입사일자, 5, 2) + ' 월 '
					+ right(CA.발급대상입사일자, 2) + ' 일 부터 ~ 현재까지'								AS 위촉기간

				, CA.발급수신처																			AS 제출처
				, CA.발급용도																			AS 용도
				, CA.비고																				AS 비고

				, left(convert(varchar(8), getdate(), 112), 4) + ' 년 '
					+ substring(convert(varchar(8), getdate(), 112), 5, 2) + ' 월 '
					+ right(convert(varchar(8), getdate(), 112), 2) + ' 일'								AS 발행일자
		from	사원_증명서발급신청						as CA (nolock)
				left outer join SY_HRCODE				as HR (nolock)	on HR.CL_CODE = 'SY06' and CA.증명서종류 = HR.CD_CODE
				left outer join	사원마스터V				as HM2 (nolock)	on CA.발급대상사번 = HM2.사원코드
				left outer join 사원마스터				as HM3 (nolock) on CA.승인_담당사번 = HM3.사원코드
				left outer join	사원마스터				as HM (nolock)	on CA.신청자사번 = HM.사원코드
				left outer join 점포마스터				as JP (nolock)	on JP.점포코드 = HM2.점포코드
		where	CA.일련번호	= @Arg1
	end
END