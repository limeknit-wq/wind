-- =============================================
-- Author:		오종민
-- Create date: 2016.04.22
-- Description:	분급대상 수수료 생성 조회, 자료생성, 월마감

-- exec P_DistributeTargetCreateIncome_분급대상수수료생성 's', '201604', '0000000001'
-- exec P_DistributeTargetCreateIncome_분급대상수수료생성 'i', '201604', '0000000001'
-- =============================================
CREATE PROCEDURE [dbo].[P_DistributeTargetCreateIncome_분급대상수수료생성](
	@구분			varchar(2)	= 's'
	, @지급년월		varchar(6)	= ''
	, @점포코드		varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @nMsg varchar(200)

	if @구분 = 's' -- 조회
	begin
		select	a.PAY_YYMM as 분급지급년월, b.본부명, b.지사명, b.지점명
				, a.NO_EMP as 사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.NO_EMP), '') as 사원명
				, a.DIVIED_SUM as 차감분할지급액, a.RETURN_SUM as 환수발생잔액지급액
				, a.EXCEPT_SUM as 제외대상잔액지급액, a.PAY_TOTAL as 분할지급총액
				, isnull(c.CLOSE_YN, 'F') as 마감여부
		from	BR_DIVIEDPAY_TOTALAMOUNT a
				inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@지급년월) b
				on a.CD_BRANCH = b.점포코드
				left outer join BR_DIVIEDPAY_CLOSE c
				on a.PAY_YYMM = c.PAY_YYMM
		where	a.PAY_YYMM = @지급년월
		order by b.순서1
	end -- end of if @구분 = 's'

	if @구분 = 'i' -- 수수료 생성
	begin
		if exists(select 1 from BR_DIVIEDPAY_CLOSE where PAY_YYMM = @지급년월 and CLOSE_YN = 'T')
		begin
			set @nMsg = '이미 마감되어 자료를 생성하실 수 없습니다.';
			Raiserror(@nMsg, 16, -1);
			return;
		end

		-- 기등록건 삭제
		delete	a
		from	BR_DIVIEDPAY_TOTALAMOUNT a
				inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@지급년월) b
				on a.CD_BRANCH = b.점포코드
		where	a.PAY_YYMM = @지급년월

		-- 자료생성
		insert into BR_DIVIEDPAY_TOTALAMOUNT(PAY_YYMM, CD_BRANCH, NO_EMP
					, DIVIED_SUM, RETURN_SUM, EXCEPT_SUM, PAY_TOTAL
					, NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY)
		select	A.PAY_YYMM, A.CD_BRANCH, A.NO_EMP
				, isnull(A.DIVIED_SUM, 0), isnull(A.RETURN_SUM, 0), isnull(A.EXCEPT_SUM, 0), isnull(A.PAY_TOTAL, 0)
				, @등록사원코드, getdate(), @등록사원코드, getdate()
		from	(
				select	AA.PAY_YYMM, AA.CD_BRANCH, AA.NO_EMP
						, sum(isnull(AA.DIVIED_SUM, 0)) as DIVIED_SUM
						, sum(isnull(AA.RETURN_SUM, 0)) as RETURN_SUM
						, sum(isnull(AA.EXCEPT_SUM, 0)) as EXCEPT_SUM
						, sum(isnull(AA.DIVIED_SUM, 0))
							+ sum(isnull(AA.RETURN_SUM, 0))
							+ sum(isnull(AA.EXCEPT_SUM, 0)) as PAY_TOTAL
				from	(
						-- 분할지급건
						select	PAY_YYMM, CD_BRANCH, NO_EMP
								, sum(PAY_AMOUNT) as DIVIED_SUM, 0 as RETURN_SUM, 0 as EXCEPT_SUM
						from	BR_DIVIEDPAY_HISTORY
						where	PAY_YYMM = @지급년월
						and		YN_TARGET = 'T'
						and		YN_FINISH = 'F'
						group by PAY_YYMM, CD_BRANCH, NO_EMP

						union all
						-- 제외
						select	PAY_YYMM, CD_BRANCH, NO_EMP, 0 as DIVIED_SUM, 0 as RETURN_SUM
								-- 2015.12.23 당월분급액도 추가해서 지급해야함
								, sum(DIVIED_AMOUNT) + sum(HOLD_AMOUNT) as EXCEPT_SUM
						from	BR_DIVIEDPAY_HISTORY
						where	PAY_YYMM = @지급년월
						and		PAY_YYMM = EXP_YYMM -- 분급월 = 제외월
						and		YN_TARGET = 'F'
						and		YN_FINISH = 'T'
						and		EXP_REASON = 'E'
						group by PAY_YYMM, CD_BRANCH, NO_EMP

						union all
						-- 환수
						select	PAY_YYMM, CD_BRANCH, NO_EMP, 0 as DIVIED_SUM
								-- 2015.12.23 당월분급액도 추가해서 지급해야함
								, sum(DIVIED_AMOUNT) + sum(HOLD_AMOUNT) as RETURN_SUM, 0 as EXCEPT_SUM
						from	BR_DIVIEDPAY_HISTORY
						where	PAY_YYMM = @지급년월
						and		PAY_YYMM = EXP_YYMM -- 분급월 = 제외월
						and		YN_TARGET = 'F'
						and		YN_FINISH = 'T'
						and		EXP_REASON = 'R'
						group by PAY_YYMM, CD_BRANCH, NO_EMP
						) AA
				group by AA.PAY_YYMM, AA.CD_BRANCH, AA.NO_EMP
				) A
				inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@지급년월) b
				on A.CD_BRANCH = b.점포코드
		where	1 = 1
	end -- end of if @구분 = 'i'

	if @구분 = 'c' -- 마감처리
	begin
		update	a
		set		CLOSE_YN	= 'T'
				, NO_MODIFY	= @등록사원코드
				, DT_MODIFY	= GETDATE()
		from	BR_DIVIEDPAY_CLOSE a
		where	PAY_YYMM	= @지급년월

		if @@ROWCOUNT = 0
		begin
			insert into BR_DIVIEDPAY_CLOSE(PAY_YYMM, CLOSE_YN, NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY)
			values(@지급년월, 'T', @등록사원코드, GETDATE(), @등록사원코드, GETDATE())
		end

		-- 자료생성 후 분할지급이력 완료처리
		update	a
		set		YN_FINISH = 'T'
		from	BR_DIVIEDPAY_HISTORY a
		where	PAY_YYMM = @지급년월
		and		YN_TARGET = 'T'
		and		YN_FINISH = 'F'
	end -- end of if @구분 = 'c'
END

