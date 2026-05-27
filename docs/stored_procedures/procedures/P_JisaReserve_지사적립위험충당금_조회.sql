-- =============================================
-- Author:		오종민
-- Create date: 2016.03.31
-- Description:	지사_적립금 및 위험충당금 조회

-- exec P_JisaReserve_지사적립위험충당금_조회 '조회', '', '201510', '201510', '0000000279'
-- exec P_JisaReserve_지사적립위험충당금_조회 '누적조회', '세로누적', '201510', '201510', '0000000279'
-- exec P_JisaReserve_지사적립위험충당금_조회 '누적조회', '가로누적', '201510', '201510', '0000000279'
-- exec P_JisaReserve_지사적립위험충당금_조회 '누적조회', '세로누적', '201510', '201510', '0000000001'
-- exec P_JisaReserve_지사적립위험충당금_조회 '자동계산', '', '201611', '201611','0000000286'
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaReserve_지사적립위험충당금_조회](
	@조회구분		varchar(10) = ''
	, @조회상세구분	varchar(10) = ''
	, @업적시작년월	varchar(8) = ''
	, @업적종료년월	varchar(8) = ''
	, @점포코드		varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n점포코드		varchar(10)
		, @n업적년도	varchar(4)

	if @점포코드 = '' or @점포코드 = '0000000001' set @n점포코드 = '%' else set @n점포코드 = @점포코드 + '%'


    if @조회구분 = '조회'
	begin
		select  a.업적년월, a.지급차수, a.점포코드, b.점포명
				, a.출금일자, a.총수수료
				, isnull(a.비례율, 0) * 100 as 비례율, isnull(a.비례금액, 0) as 비례금액
				, isnull(a.자본적립율, 0) * 100 as 자본적립율, isnull(a.자본적립금액, 0) as 자본적립금액
				, isnull(a.위험충당율, 0) * 100 as 위험충당율, isnull(a.위험충당금액, 0) as 위험충당금액
				, isnull(a.위험충당율2, 0) * 100 as 위험충당율2, isnull(a.위험충당금액2, 0) as 위험충당금액2
				, isnull(a.배출금액, 0) as 배출금액
				, isnull(a.세금율, 0) * 100 as 세금율, isnull(a.세금, 0) as 세금
				, isnull(a.본사운영경비, 0) as 본사운영경비, isnull(a.전산운영비, 0) as 전산운영비, isnull(a.지사경비, 0) as 지사경비
				, isnull(a.기타공제1, 0) as 기타공제1, isnull(a.기타공제2, 0) as 기타공제2
				, isnull(a.차입금이자율, 0) * 100 as 차입금이자율, isnull(a.차입금이자, 0) as 차입금이자
				, isnull(a.보낸돈, 0) as 보낸돈
				, isnull(a.자본적립금액, 0) + isnull(a.위험충당금액, 0) + isnull(a.위험충당금액2, 0) as 적립금합계
				, a.계좌번호, a.은행명, a.예금주, a.등록사원코드
		from	수수료지사별출금 a
				left outer join 점포마스터 b
				on a.점포코드 = b.점포코드
		where	a.점포코드 like @n점포코드+'%'
		and		a.업적년월 between @업적시작년월 and @업적종료년월
		and		a.점포코드 <> '0000000001'
		order by a.업적년월, b.순서1
	end

	if @조회구분 = '누적조회'
	begin
		if @조회상세구분 = '세로누적'
		begin
			select  a.업적년월, '' as 지급차수
					, @점포코드 as 점포코드
					, case when @n점포코드 = '%' then '전체' else isnull((select 점포명 from 점포마스터 where 점포코드 = @점포코드), '') end as 점포명
					, max(a.출금일자) as 출금일자, sum(a.총수수료) as 총수수료
					, max(isnull(a.자본적립율, 0)) * 100 as 자본적립율, sum(a.자본적립금액) as 자본적립금액
					, max(isnull(a.위험충당율, 0)) * 100 as 위험충당율, sum(a.위험충당금액) as 위험충당금액
					, max(isnull(a.위험충당율2, 0)) * 100 as 위험충당율2, sum(a.위험충당금액2) as 위험충당금액2
					, isnull(sum(a.적립금합계), 0) as 적립금합계
					, '' as 계좌번호, '' as 은행명, '' as 예금주
			from	수수료지사별출금 a
			where	a.업적년월 between @업적시작년월 and @업적종료년월
			and		a.점포코드 like @n점포코드
			and		a.점포코드 <> '0000000001'
			group by a.업적년월
		end

		if @조회상세구분 = '가로누적'
		begin
			select @n업적년도 = left(@업적시작년월, 4)

			select	T1.본부명, T1.점포명
					, sum(T1.AMOUNT_01) as m1, sum(T1.AMOUNT_02) as m2, sum(T1.AMOUNT_03) as m3
					, sum(T1.AMOUNT_04) as m4, sum(T1.AMOUNT_05) as m5, sum(T1.AMOUNT_06) as m6
					, sum(T1.AMOUNT_07) as m7, sum(T1.AMOUNT_08) as m8, sum(T1.AMOUNT_09) as m9
					, sum(T1.AMOUNT_10) as m10, sum(T1.AMOUNT_11) as m11, sum(T1.AMOUNT_12) as m12
			from	(select	case when right(T.본부명, 2) = '본부' then '본사' else '사업단' end as 본부명, T.점포명
							, case when right(T.업적년월, 2) = '01' then T.AMOUNT else 0 end as AMOUNT_01
							, case when right(T.업적년월, 2) = '02' then T.AMOUNT else 0 end as AMOUNT_02
							, case when right(T.업적년월, 2) = '03' then T.AMOUNT else 0 end as AMOUNT_03
							, case when right(T.업적년월, 2) = '04' then T.AMOUNT else 0 end as AMOUNT_04
							, case when right(T.업적년월, 2) = '05' then T.AMOUNT else 0 end as AMOUNT_05
							, case when right(T.업적년월, 2) = '06' then T.AMOUNT else 0 end as AMOUNT_06
							, case when right(T.업적년월, 2) = '07' then T.AMOUNT else 0 end as AMOUNT_07
							, case when right(T.업적년월, 2) = '08' then T.AMOUNT else 0 end as AMOUNT_08
							, case when right(T.업적년월, 2) = '09' then T.AMOUNT else 0 end as AMOUNT_09
							, case when right(T.업적년월, 2) = '10' then T.AMOUNT else 0 end as AMOUNT_10
							, case when right(T.업적년월, 2) = '11' then T.AMOUNT else 0 end as AMOUNT_11
							, case when right(T.업적년월, 2) = '12' then T.AMOUNT else 0 end as AMOUNT_12
					 from	(select	a.업적년월
									, b.본부명, b.점포명
									, isnull(sum(적립금합계), 0) as AMOUNT
							 from	수수료지사별출금 a
									left outer join 점포마스터v b
									on a.점포코드 = b.점포코드
							 where	1 = 1
							 and	a.업적년월 between @n업적년도 + '01' and @n업적년도 + '12'
							 and	a.점포코드 like @n점포코드 + '%'
							 and	a.점포코드 <> '0000000001'
							 group by a.업적년월, b.본부명, b.점포명) T
					) T1
			group by T1.본부명, T1.점포명
			order by 본부명
		end
	end

	if @조회구분 = '자동계산'
	begin

		/*
		--배출한지사
		SELECT CD_COMPANY FROM IS_PAYINGOUT WHERE ACCYYMM ='201611' AND  CD_COMPANY = CD_OUT_COMPANY  AND CD_COMPANY = '0000000286' GROUP BY CD_COMPANY
		--배출된지사
		SELECT CD_OUT_COMPANY, SUM(RESERVEAMOUNT1) FROM IS_PAYINGOUT WHERE  ACCYYMM ='201611'  AND CD_COMPANY <> CD_OUT_COMPANY   AND CD_OUT_COMPANY = '0000000286' GROUP BY CD_OUT_COMPANY
		*/
	
		SELECT  CD_OUT_COMPANY, SUM(RESERVEAMOUNT1) AS RESERVEAMOUNT1
		
		INTO	#TEMP_배출
		
		FROM	IS_PAYINGOUT
		WHERE	ACCYYMM = @업적시작년월
		AND CD_COMPANY <> CD_OUT_COMPANY 
		GROUP BY CD_OUT_COMPANY
		
		select	A.ACCYYMM as 업적년월, A.CD_COMPANY as 점포코드, B.점포명
				, A.PAYCHASU AS 지급차수
				, A.PAYINGOUTDT as 출금일자, A.WIL_PAYMENT as 총수수료
				, A.EXPENSERATE as 자본적립율, A.EXPENSEAMOUNT as 자본적립금액
				, A.RESERVERATE as 위험충당율, A.RESERVEAMOUNT as 위험충당금액
				, A.RESERVERATE1 as 위험충당율2
				--, CASE WHEN ISNULL(C.RESERVEAMOUNT1,0) = 0 THEN A.RESERVEAMOUNT1 ELSE  ISNULL(C.RESERVEAMOUNT1,0) END as 위험충당금액2 --A.RESERVEAMOUNT1 as 위험충당금액2
				, ISNULL(C.RESERVEAMOUNT1,0) as 위험충당금액2 --A.RESERVEAMOUNT1 as 위험충당금액2
				, A.DISCHARGE as 적립금합계
				, A.ACCOUNTNUM as 계좌번호, A.BANKNM as 은행명, A.DEPOSITOR as 예금주
				, A.CAPITALAMOUNT AS 비례금액
				, A.DISCHARGE AS 배출금액
				, A.TAXAMOUNT AS 세금
				, A.OPEREXPENSE AS 본사운영경비
				, A.SYSTEMEXPENSE AS 전산운영비
				, A.BRANCHEXPENSE AS 지사경비
				, A.WAS_PAYMENT	AS 보낸돈
				, A.ETC_DEMP1	AS 기타공제1
				, A.ETC_DEMP2	AS 기타공제2
				, A.EVAL_DOWNRATE		AS  점포평가공제비율
				, A.EVAL_DOWNAMOUNT		AS 	점포평가공제금액
				, A.LOANRATE			AS 차입금이자율
				, A.LOANAMOUNT			AS 차입금이자
 
				, CHECK_REC				AS 송금확정여부

		from	(
				select	ACCYYMM, A.CD_COMPANY
						, isnull(max(A.PAYCHASU),0) AS PAYCHASU
						, convert(varchar(10), getdate(), 112) as PAYINGOUTDT
						, isnull(sum(A.WIL_PAYMENT), 0) as WIL_PAYMENT

						, isnull(max(A.CAPITALRATE), 0) * 100 as CAPITALRATE
						, isnull(sum(A.CAPITALAMOUNT), 0) as CAPITALAMOUNT

						, isnull(max(A.TAXRATE), 0) * 100 as TAXRATE
						, isnull(sum(A.TAXAMOUNT), 0) as TAXAMOUNT

						, isnull(max(A.EXPENSERATE), 0) * 100 as EXPENSERATE
						, isnull(sum(A.EXPENSEAMOUNT), 0) as EXPENSEAMOUNT		-- 자본적립 금액

						, isnull(max(A.RESERVERATE), 0) * 100 as RESERVERATE
						, isnull(sum(A.RESERVEAMOUNT), 0) as RESERVEAMOUNT

						, isnull(max(A.LOANRATE), 0) * 100	as LOANRATE
						, isnull(sum(A.LOANAMOUNT), 0)		as LOANAMOUNT

						, isnull(sum(A.OPEREXPENSE), 0) as OPEREXPENSE
						, isnull(sum(A.SYSTEMEXPENSE), 0) as SYSTEMEXPENSE
						, isnull(sum(A.BRANCHEXPENSE), 0) as BRANCHEXPENSE

						, isnull(sum(A.ETC_DEMP1),0) AS ETC_DEMP1
						, isnull(sum(A.ETC_DEMP2),0) AS	ETC_DEMP2

						, isnull(sum(A.WAS_PAYMENT), 0) as WAS_PAYMENT

						, isnull(max(A.RESERVERATE1), 0) as RESERVERATE1		-- 위험충당금율 II
						, isnull(sum(A.RESERVEAMOUNT1), 0) as RESERVEAMOUNT1	-- 위험충당금 II
						, isnull(sum(A.RESERVEAMOUNT), 0) + isnull(sum(A.RESERVEAMOUNT1), 0) as DISCHARGE	-- 배출금액


			
						, max(A.CD_OUT_COMPANY) as CD_OUT_COMPANY				-- 배출지사

						, max(A.EVAL_DOWNRATE)					AS EVAL_DOWNRATE
						, isnull(sum(A.EVAL_DOWNAMOUNT), 0)		AS EVAL_DOWNAMOUNT
						 
			
						, max(A.CHECK_REC)						AS CHECK_REC

						, B.ACCOUNTNUM, C.BANKNM, C.DEPOSITOR

	

						, case when A.CD_COMPANY = max(A.CD_OUT_COMPANY) then 1 else 2 end as NO_SORT
				from	(
						select	ACCYYMM, CD_COMPANY, ISRCORPCD, PAYCHASU, CD_PAYTYPE, PAYINGOUTDT, CD_OUT_COMPANY, WIL_PAYMENT
								, RETURNAMOUNT, CAPITALRATE, CAPITALAMOUNT, EXPENSERATE, EXPENSEAMOUNT
								, RESERVERATE, RESERVEAMOUNT, PROPORRATE, PROPORAMOUNT
								, RECRUITRATE, RECRUITAMOUNT, INTRODUCTION_OLD, INTRODUCTION, DISCHARGE
								, RESERVERATE1, RESERVEAMOUNT1, TAXRATE, TAXAMOUNT, OPEREXPENSE
								, SYSTEMEXPENSE, BRANCHEXPENSE, ETC_DEMP1, ETC_DEMP2
								, LOANRATE, LOANAMOUNT, WAS_PAYMENT, PAYABLE, CHECK_REC
								, ACCOUNTNUM, DEPOSITOR, BANKNM, BIGO
								, EVAL_DOWNRATE, EVAL_DOWNAMOUNT
						from	IS_PAYINGOUT
						) A
						left outer join 점포_계좌정보 B
						on A.CD_COMPANY = B.CD_COMPANY
						AND B.ACC_ITEMCD = 'A02'
						left outer join 점포_계좌마스터	C
						on B.ACCOUNTNUM = C.ACCOUNTNUM
				where	A.ACCYYMM = @업적시작년월
				and		A.CD_COMPANY like @n점포코드 -- 배출된지사, CD_OUT_COMPANY -- 배출지사
				and		A.CD_COMPANY <> '0000000001'
				group by A.ACCYYMM, A.CD_COMPANY, B.ACCOUNTNUM, C.BANKNM, C.DEPOSITOR
				) A
				LEFT OUTER JOIN #TEMP_배출 C on A.CD_COMPANY = C.CD_OUT_COMPANY
				left outer join 점포마스터 B on A.CD_COMPANY = B.점포코드
				
				
		ORDER BY b.순서1, A.CD_COMPANY

		


		--SELECT CD_COMPANY,RESERVEAMOUNT1  FROM IS_PAYINGOUT WHERE ACCYYMM ='201611' AND  CD_COMPANY = CD_OUT_COMPANY  AND CD_COMPANY = '0000000286'
	end
end
