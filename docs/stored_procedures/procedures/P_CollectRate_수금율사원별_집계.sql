-- =============================================
-- Author:		오종민
-- Create date: 2016.07.12
-- Description:	월별 수금율 자료 생성

-- exec P_CollectRate_수금율사원별_집계 '201801', 'ISR101', 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectRate_수금율사원별_집계](
	@업적년월		varchar(6)	= ''
	, @보험사코드	varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT on;

	declare
		@n업적년월		varchar(6)
		, @n전년월		varchar(6)
		, @n전전년월	varchar(6)
		, @n승인일		varchar(2)
		, @n보험사코드	varchar(10)
		
		, @n그룹번호	bigint

	select @n업적년월	= @업적년월
	select @n전년월		= convert(varchar(6), dateadd(month, -1, convert(datetime, @n업적년월 + '01', 112)), 112)
	select @n전전년월	= convert(varchar(6), dateadd(month, -2, convert(datetime, @n업적년월 + '01', 112)), 112)
	select @n승인일		= substring(convert(varchar(8), getdate(), 112), 7, 2)
	select @n보험사코드	= case when isnull(@보험사코드, '') <> '' then '%' + @보험사코드 + '%' else '%%' end

	select @n그룹번호	= case when IDENT_CURRENT('SY_AUTO_EXEC_PROC_HIS') = IDENT_SEED('SY_AUTO_EXEC_PROC_HIS') 
						       then IDENT_SEED('SY_AUTO_EXEC_PROC_HIS')
						  else IDENT_CURRENT('SY_AUTO_EXEC_PROC_HIS') + IDENT_INCR('SY_AUTO_EXEC_PROC_HIS')
						  end


	-- 프로시저 시작 상태 등록
	insert into SY_AUTO_EXEC_PROC_HIS(DT_WORK, PROC_NAME
				, PARAM_NAME, STS_WORK, GROUP_NO, NO_REGIST, DT_REGIST)
	values		(CONVERT(NVARCHAR(8), GETDATE(), 112), 'P_CollectRate_Batch01_수금율월별집계'
				, '@업적년월=' + @업적년월 + ',@보험사코드='+@보험사코드+ ',@등록사원코드=' + @등록사원코드, '시작', @n그룹번호, @등록사원코드, GETDATE())
	

	-- 기등록 삭제
	delete	a
	from	계약_수금마스터_일자별내역 a
	where	업적년월 = @업적년월
	--and		보험사코드 like @n보험사코드
	and		보험사코드 = @보험사코드


	-- 자료 Insert
 insert into 계약_수금마스터_일자별내역(업적년월, 점포코드, 사원코드, 보험사코드, 증권번호, 납입회차
			, 최종등록일자, 납입방법, 최종월도
			, 납입구분
			, 책임건, 보험료
			, 책임보험료
			, 전월입금일자, 전월입금보험료
			, 당월입금일자, 당월입금보험료
			, 당월누적입금액
			, 수금이력참조월, 수금상태, 수금방법, 이체일자
			, 계약일자, 계약자명, 계약자연락처
			, 등록사원코드, 수정사원코드)
 select	RD.업적년월, HU.직상점포코드, RD.사원코드, RD.보험사코드, CONVERT(varchar(20),RD.증권번호), RD.납입회차
			, RD.최종등록일자, OC.납입주기 as 납입방법, RD.최종월도
			, case when RD.책임건 > 0 then 'M' else 'P' end as 납입구분
			, isnull(RD.책임건, 0) as 책임건, isnull(RD.보험료, 0) as 보험료
			, isnull(case when RD.책임건 < 0 then 0 else isnull(RD.책임건, 0) end * RD.보험료, 0) as 책임보험료
			, isnull(RD.전월입금일자, '') as 전월입금일자, isnull(RD.전월입금보험료, 0) as 전월입금보험료
			, isnull(RD.당월입금일자, '') as 당월입금일자, isnull(RD.당월입금보험료, 0) as 당월입금보험료
			, isnull(RD.당월누적입금액, 0) as 당월누적입금액			  
			, RD.수금이력참조월, RD.수금상태, RD.수금방법, RD.이체일자
			, OC.계약일자, OC.계약자명, OC.계약자전화번호 as 계약자연락처
			, @등록사원코드 등록사원, @등록사원코드 수정사원
		--	 into tmp_수금마스터_일자별내역
 	from	(	
				select	업적년월			=	@업적년월
						, 사원코드			=	DP.관리사원코드
						, 증권번호			=	DP.증권번호
						, 납입회차			=	case	-- 당월체크
												when PM1.납입회차 is null
												then	case	-- 전월체크
														when PM2.납입회차 is null
														then	case	-- 전전월체크
																when PM3.납입회차 is null
																then	''
																else	-- 전전월수금이력
																		PM3.납입회차
																end
														else	-- 전월수금이력
																PM2.납입회차
														end
												else	-- 당월수금이력
														PM1.납입회차
												end

						, 보험사코드		=	DP.보험사코드
						, 최종등록일자		=	case	-- 당월체크
												when PM1.수금반영일자 is null
												then	case	-- 전월체크
														when PM2.수금반영일자 is null
														then	case	-- 전전월체크
																when PM3.수금반영일자 is null
																then	''
																else	-- 전전월수금이력
																		PM3.수금반영일자
																end
														else	-- 전월수금이력
																PM2.수금반영일자
														end
												else	-- 당월수금이력
														PM1.수금반영일자
												end

						, 최종월도			=	case	-- 당월체크
												when PM1.입금보험료 is null
												then	case	-- 전월체크
														when PM2.입금보험료 is null
														then	case	-- 전전월체크
																when PM3.입금보험료 is null
																then	''
																else	-- 전전월수금이력
																		isnull(PM3.최종월도, '')
																end
														else	-- 전월수금이력
																isnull(PM2.최종월도, '')
														end
												else	-- 당월수금이력
														isnull(PM1.최종월도, '')
												end

						-- 책임건 최종월도와 기준월 차이로 계산
						-- 2013.09.13 전월 수금이력에서 기준월과 최종월도 차이와 입금액을 체크해 책임건 산출
						, 책임건			=	-- 당월체크
												case when isdate(isnull(PM1.최종월도, '') + '01') = 1
												then	-- 당월수금이력
														case when (datediff(month, convert(datetime, PM1.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 0
														then	1
														else	case
																when (datediff(month, convert(datetime, PM1.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM1.입금보험료, 0) > 0
																then	1
																when (datediff(month, convert(datetime, PM1.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM1.입금보험료, 0) = 0
																then	-- 전월입금액 완료건이 당월 0원 오는 경우가 있음
																		case when isdate(isnull(PM2.최종월도, '') + '01') = 1
																		then	-- 전월수금이력
																				case
																				when (datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 0
																				then	1
																				else	case
																						when (datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM2.입금보험료, 0) > 0
																						then	1
																						when (datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM2.입금보험료, 0) = 0
																						then	2
																						when (datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) > 1
																						then	(datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112)))
																						else	(datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) - 1		--마이너스값(-) -1증가 값
																						end
																				end
																		else	-- 전전월체크
																				case when isdate(isnull(PM3.최종월도, '') + '01') = 1
																				then	-- 전전월수금이력
																						case
																						when (datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 0
																						then	1
																						else	case
																								when (datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM3.입금보험료, 0) > 0
																								then	1
																								when (datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM3.입금보험료, 0) = 0
																								then	2
																								when (datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) > 1
																								then	(datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112)))
																								else	(datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) - 1		--마이너스값(-) -1증가 값
																								end
																						end
																				else	-- 보유계약
																						case when isdate(isnull(DP.최종납입월도, '') + '01') = 1
																						then	--
																								case when (datediff(month, convert(datetime, DP.최종납입월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 0
																								then	1
																								else	case when (datediff(month, convert(datetime, DP.최종납입월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) > 0
																										then	(datediff(month, convert(datetime, DP.최종납입월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) + 1
																										else	(datediff(month, convert(datetime, DP.최종납입월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) - 1		--마이너스값(-) -1증가 값
																										end
																								end
																						else	0
																						end
																				end
																		end
																else 0
																end
														end
												else	-- 전월체크
														case when isdate(isnull(PM2.최종월도, '') + '01') = 1
														then	-- 전월수금이력
																case
																when (datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 0
																then	1
																else	case
																		when (datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM2.입금보험료, 0) > 0
																		then	1
																		when (datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM2.입금보험료, 0) = 0
																		then	2
																		when (datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) > 1
																		then	(datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112)))
																		else	(datediff(month, convert(datetime, PM2.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) - 1		--마이너스값(-) -1증가 값
																		end
																end
														else	-- 전전월체크
																case when isdate(isnull(PM3.최종월도, '') + '01') = 1
																then	-- 전전월수금이력
																		case
																		when (datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 0
																		then	1
																		else	case
																				when (datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM3.입금보험료, 0) > 0
																				then	1
																				when (datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 1 and isnull(PM3.입금보험료, 0) = 0
																				then	2
																				when (datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) > 1
																				then	(datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112)))
																				else	(datediff(month, convert(datetime, PM3.최종월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) - 1		--마이너스값(-) -1증가 값
																				end
																		end
																else	-- 보유계약
																		case when isdate(isnull(DP.최종납입월도, '') + '01') = 1
																		then	--
																				case when (datediff(month, convert(datetime, DP.최종납입월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) = 0
																				then	1
																				else	case when (datediff(month, convert(datetime, DP.최종납입월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) > 0
																						then	(datediff(month, convert(datetime, DP.최종납입월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) + 1
																						else	(datediff(month, convert(datetime, DP.최종납입월도 + '01', 112), convert(datetime, @업적년월 + '01', 112))) - 1		--마이너스값(-) -1증가 값
																						end
																				end
																		else	0
																		end
																end
														end
												end
										
						, 보험료			=	case	-- 당월체크
												when isnull(DP.실보험료, 0) = 0
												then	case when PM1.보험료 is null
														then	case	-- 전월체크
																when PM2.보험료 is null
																then	case	-- 전전월체크
																		when PM3.보험료 is null
																		then	null
																		else	-- 전전월 보험료
																				PM3.보험료
																		end
																else	-- 전월 보험료
																		PM2.보험료
																end
														else	-- 당월 보험료
																PM1.보험료
														end
												else	-- 보유계약
														DP.실보험료
												end
						-- 전월(입금일자, 입금액)
						, 전월입금일자		=	PM2.최종입금일
						, 전월입금보험료	=	PM2.입금보험료
						-- 당월(입금일자, 입금액)
						, 당월입금일자		=	PM1.최종입금일
						, 당월입금보험료	=	PM1.입금보험료
						-- 당월누적금액
						, 당월누적입금액	=	PM0.입금보험료

						, 수금이력참조월	=	case	-- 당월체크
												when PM1.입금보험료 is null
												then	case	-- 전월체크
														when PM2.입금보험료 is null
														then	case	-- 전전월체크
																when PM3.입금보험료 is null
																then	null
																else	-- 전전월입금
																		'전전월수금'
																end
														else	-- 전월입금
																'전월수금'
														end
												else	-- 당월입금
														'당월수금'
												end

						, 수금상태			=	case	-- 당월체크
												when PM1.입금보험료 is not null and PM1.입금보험료 > 0
												then	'입금'
												else	'미입금'
												end
						, 수금방법			=	case	-- 당월체크
												when PM1.수금방법 is null
												then	case	-- 전월체크
														when PM2.수금방법 is null
														then	case	-- 전전월체크
																when PM3.수금방법 is null
																then	''
																else	-- 전전월수금방법
																		PM3.수금방법
																end
														else	-- 전월수금방법
																PM2.수금방법
														end
												else	-- 당월수금방법
														PM1.수금방법
												end
						, 이체일자			=	case	-- 당월체크
												when PM1.이체일자 is null
												then	case	-- 전월체크
														when PM2.이체일자 is null
														then	case	-- 전전월체크
																when PM3.이체일자 is null
																then	''
																else	-- 전전월이체일
																		PM3.이체일자
																end
														else	-- 전월이체일
																PM2.이체일자
														end
												else	-- 당월이체일
														PM1.이체일자
												end

						, 연체횟수			=	case	-- 당월체크
												when PM1.최종월도 is null
												then	case	-- 전월체크
														when PM2.최종월도 is null
														then	case	-- 전전월체크
																when PM3.최종월도 is null
																then	''
																else	-- 전전월수금이력
																		datediff(month, convert(datetime, PM3.최종월도 + '01', 120), convert(datetime, @업적년월 + '01', 112))
																end
														else	-- 전월수금이력
																datediff(month, convert(datetime, PM2.최종월도 + '01', 120), convert(datetime, @업적년월 + '01', 112))
														end
												else	-- 당월수금이력
														datediff(month, convert(datetime, PM1.최종월도 + '01', 120), convert(datetime, @업적년월 + '01', 112))
												end

			from	계약마스터 as DP (nolock)

					left outer join	(
						-- 당월 누적금액
						select	증권번호		= CL.증권번호
								, 보험사코드	= CL.보험사코드
								, 입금보험료	= sum(CL.입금보험료)	-- 입금보험료
						from	계약_수금마스터 as CL (nolock)
								--inner join F_수금리스트(@업적년월, '', '') as FN
								--on CL.업적년월 = FN.업적년월
								--and CL.보험사코드 = FN.보험사코드
								--and CL.증권번호 = FN.증권번호
								--and CL.납입회차 = FN.납입회차
						where	1 = 1
						and		CL.업적년월 = @업적년월
						group by CL.보험사코드, CL.증권번호
					) as PM0
					on DP.보험사코드 = PM0.보험사코드
					and DP.증권번호 = PM0.증권번호

					left outer join	(
						-- 당월 수금이력
						select	증권번호		= CL.증권번호
								, 보험사코드	= CL.보험사코드
								, 업적년월		= max(CL.업적년월)
								, 최종월도		= max(CL.최종월도)
								, 보험료		= max(CL.보험료)		-- 보험료
								, 입금보험료	= sum(CL.입금보험료)	-- 입금보험료
								, 최종입금일	= max(CL.최종입금일)	-- 입금일
								, 납입회차		= max(CL.납입회차)		-- 납입회차
								, 수금반영일자	= max(CL.수금반영일자)	-- 수금최종반영일자
								, 수금방법		= max(CL.수금방법)		-- 수금방법
								, 이체일자		= max(CL.이체일자)		-- 이체일
						from	계약_수금마스터 as CL (nolock)
						where	1 = 1
						and		CL.업적년월 = @업적년월
						and		CL.수금상태 = 'IS01'
						and     isdate(CL.최종월도+'01') = 1
						group by CL.보험사코드, CL.증권번호
					) as PM1
					on DP.보험사코드 = PM1.보험사코드
					and DP.증권번호 = PM1.증권번호

					left outer join	(
						-- 전월 수금이력
						select	증권번호		= CL.증권번호
								, 보험사코드	= CL.보험사코드
								, 업적년월		= max(CL.업적년월)
								, 최종월도		= max(CL.최종월도)
								, 보험료		= max(CL.보험료)		-- 보험료
								, 입금보험료	= sum(CL.입금보험료)	-- 입금보험료
								, 최종입금일	= max(CL.최종입금일)	-- 입금일
								, 납입회차		= max(CL.납입회차)		-- 납입회차
								, 수금반영일자	= max(CL.수금반영일자)	-- 수금최종반영일자
								, 수금방법		= max(CL.수금방법)		-- 수금방법
								, 이체일자		= max(CL.이체일자)		-- 이체일
						from	계약_수금마스터 as CL (nolock)
								--inner join F_수금리스트(@n전년월, '', '') as FN
								--on CL.업적년월 = FN.업적년월
								--and CL.보험사코드 = FN.보험사코드
								--and CL.증권번호 = FN.증권번호
								--and CL.납입회차 = FN.납입회차
						where	1 = 1
						and		CL.업적년월 = @n전년월
						and		CL.수금상태 = 'IS01'
						and     isdate(CL.최종월도+'01') = 1
						group by CL.보험사코드, CL.증권번호
					) as PM2
					on DP.보험사코드 = PM2.보험사코드
					and DP.증권번호 = PM2.증권번호

					left outer join	(
						-- 전전월 수금이력
						select	증권번호		= CL.증권번호
								, 보험사코드	= CL.보험사코드
								, 업적년월		= max(CL.업적년월)
								, 최종월도		= max(CL.최종월도)
								, 보험료		= max(CL.보험료)		-- 보험료
								, 입금보험료	= sum(CL.입금보험료)	-- 입금보험료
								, 최종입금일	= max(CL.최종입금일)	-- 입금일
								, 납입회차		= max(CL.납입회차)		-- 납입회차
								, 수금반영일자	= max(CL.수금반영일자)	-- 수금최종반영일자
								, 수금방법		= max(CL.수금방법)		-- 수금방법
								, 이체일자		= max(CL.이체일자)		-- 이체일
						from	계약_수금마스터 as CL (nolock)
								--inner join F_수금리스트(@n전전년월, '', '') as FN
								--on CL.업적년월 = FN.업적년월
								--and CL.보험사코드 = FN.보험사코드
								--and CL.증권번호 = FN.증권번호
								--and CL.납입회차 = FN.납입회차
						where	1 = 1
						and		CL.업적년월 = @n전전년월
						and		CL.수금상태 = 'IS01'
						and     isdate(CL.최종월도+'01') = 1
						group by CL.보험사코드, CL.증권번호
					) as PM3
					on DP.보험사코드 = PM3.보험사코드
					and DP.증권번호 = PM3.증권번호

					left outer join  사원마스터v as HU
					on DP.관리사원코드 = HU.사원코드

					left outer join F_ORG_TopDown('0000000001') as BR
					on HU.직상점포코드 = BR.점포코드
			where	1 = 1
			--and		DP.보험사코드 like @n보험사코드
			and		DP.보험사코드 = @보험사코드
			and		isnull(DP.보종코드, '없음') in ('없음','생종','생보','생연','생저','생단','생실','생금','생변','생변종','손보','손연','손저','손재','손실','일시','기타')
			and		DP.납입주기 not in ('일시납','연납','8월납','6월납','4회납','3월납','2월납')
			) as RD

			left outer join 계약마스터 as OC (nolock)
			on RD.보험사코드 = OC.보험사코드
			and RD.증권번호 = OC.증권번호

			left outer join 사원마스터v	as HU
			on OC.관리사원코드 = HU.사원코드

			left outer join F_ORG_TopDown('0000000001') as BR
			on HU.직상점포코드 = BR.점포코드
			
	where	1 = 1
	and		BR.점포코드 is not null
	and		RD.연체횟수 between 0 and 2
	and		isnull(RD.최종월도, '') <> ''
	and		RD.책임건 < 3
	and		RD.책임건 <> 0
	--and		RD.보험사코드 = @n보험사코드
	and		RD.보험사코드 = @보험사코드


	-- 프로시저 종료 상태 등록
	insert into SY_AUTO_EXEC_PROC_HIS(DT_WORK, PROC_NAME
				, PARAM_NAME, STS_WORK, GROUP_NO, NO_REGIST, DT_REGIST)
	values		(CONVERT(NVARCHAR(8), GETDATE(), 112), 'P_CollectRate_Batch01_수금율월별집계'
				,  '@업적년월=' + @업적년월 + ',@보험사코드='+@보험사코드+ ',@등록사원코드=' + @등록사원코드, '종료', @n그룹번호, @등록사원코드, GETDATE())
end
 

 -- select * from SY_AUTO_EXEC_PROC_HIS where DT_WORK = '20180504'
  