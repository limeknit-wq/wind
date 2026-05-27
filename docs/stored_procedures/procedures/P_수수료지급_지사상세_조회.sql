-- =============================================
-- Author:		오종민
-- Create date: 2017.07.26
-- Description:	지사별 수수료 상세 조회

-- select * from 수수료지급_지사상세 where 업적년월 = '201705' order by 업적년월 desc
-- exec P_수수료지급_지사상세_조회 '201709','0000000175',NULL,'Y','','00'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_지사상세_조회](
	@업적년월   varchar(8)	= ''
	,@점포코드	varchar(10)	= ''
	,@사원코드  varchar(20)	= ''
	,@YN        varchar(1)	= '' -- Y:0원 포함, N:0원 미포함
	,@재직구분  varchar(20)	= '' -- '',재직,퇴직,위촉,해촉
	,@권한		varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n재직구분	varchar(20)	= ''
		,@nYN		varchar(1)	= ''
		,@수수료마감체크 AS INT = 0

--#########################################
   --	마감체크
   SELECT @수수료마감체크 = count(수수료정산_지사오픈)
   from SY_마감관리_지사수수료_정산마감
   where 업적년월 = @업적년월



   IF ( @수수료마감체크 = 0 )
   BEGIN
		Raiserror('해당월 데이터가 없습니다.',16, 1, '', '', '')
		return;
   END

   IF ( @권한 <> '00' )
   BEGIN

	--Raiserror('현재 작업중입니다. 완료되면 이 메시지가 뜨지 않고 정상조회 됩니다.',16, 1, '', '', '')
	--return;

	IF EXISTS (SELECT 'x' from SY_마감관리_지사수수료_정산마감   

				  where 수수료정산_지사오픈 = 'F' AND 업적년월 = @업적년월)
	   BEGIN
			Raiserror('본사마감후 조회가 가능합니다.',16, 1, '', '', '')
			return;
	   END
   END   
   --#########################################
   

	select @n재직구분	= case when isnull(@재직구분, '') = '' then '%' else @재직구분 + '%' end
	select @nYN			= isnull(@YN, 'N')

	if @nYN = 'N'
	begin
		if isnull(@사원코드, '') <> ''
		begin
			select  a.업적년월,a.사원코드,b.사원명,b.재직여부 as 재직구분,d.지사 as 지사코드,d.지사명
					,a.원장수수료,a.전월미환수잔액,a.업적수수료_자동,a.업적수수료_수동,a.유사수당_세금미공제,a.유사수당_세금공제,a.현금시책_세금미공제,a.현금시책_세금공제
					,a.세전기타_자동,a.세전기타_수동, a.수수료계, case when @업적년월 > '201709' then a.수수료계+a.유사수당_세금미공제+a.유사수당_세금공제 else a.수수료계 end as 과표계
					,a.소득세,a.주민세,a.차인지급액,a.세후기타_자동, a.세후기타_수동, isnull(a.세후경비_경리,0) 세후경비_경리, isnull(c.적립율,0) 적립율, isnull(a.적립금,0) 적립금, isnull(a.수기적립금,0) 수기적립금
					,isnull(a.수수료총액,0) 수수료총액
					,a.기지급액,isnull(a.실지급액,0) 실지급액,a.비고, isnull(e.본사마감,'N') 본사마감, isnull(e.지사마감,'N') 지사마감
			from	수수료지급_지사상세 as a (nolock)

					inner join 사원점포변경이력_시점별V as d (nolock) 
					on a.사원코드 = d.사원코드 and @업적년월 between d.시작년월 and d.종료년월

					inner join 사원마스터v as b (nolock)
					on a.사원코드 = b.사원코드
					--and (b.직책코드 <> 'C00' or (b.직책코드='C00' and isnull(b.수수료지사장여부,'F') IN ('F','') ) ) -- 상세리스트는 보여줄때만 지사장 제외 집계는 포함

					left outer join 점포_수수료지사장이력 f (nolock) 
									on d.지사 = f.점포코드 
									and @업적년월 between f.시작년월 and f.종료년월
									and d.사원코드 = f.사원코드

					left outer join (select 사원코드, max(적립율) 적립율 from 지급_유지규정_표준_사원 group by 사원코드) c 
					on a.사원코드 = c.사원코드

					left outer join 수수료마감 e (nolock) on b.점포코드 = e.점포코드 and e.업적월 = a.업적년월

			where	a.업적년월 = @업적년월
			and		a.사원코드 = @사원코드
			and		a.원장수수료 > 0
			and		f.사원코드 is null

		end
		else
		begin
			select	a.업적년월,a.사원코드,b.사원명,b.재직여부 as 재직구분,d.지사 as 지사코드,d.지사명
					,a.원장수수료,a.전월미환수잔액,a.업적수수료_자동,a.업적수수료_수동,a.유사수당_세금미공제,a.유사수당_세금공제,a.현금시책_세금미공제,a.현금시책_세금공제
					,a.세전기타_자동,a.세전기타_수동,a.수수료계,case when @업적년월 > '201709' then a.수수료계+a.유사수당_세금미공제+a.유사수당_세금공제 else a.수수료계 end as 과표계
					,a.소득세,a.주민세,a.차인지급액,a.세후기타_자동,a.세후기타_수동,isnull(a.세후경비_경리,0) 세후경비_경리, isnull(c.적립율,0) 적립율, isnull(a.적립금,0) 적립금, isnull(a.수기적립금,0) 수기적립금
					,isnull(a.수수료총액,0) 수수료총액
					,a.기지급액,isnull(a.실지급액,0) 실지급액,a.비고, isnull(e.본사마감,'N') 본사마감, isnull(e.지사마감,'N') 지사마감
            from    수수료지급_지사상세 as a (nolock)

					inner join 사원점포변경이력_시점별V as d (nolock) 
									on a.사원코드 = d.사원코드 and @업적년월 between d.시작년월 and d.종료년월

                    inner join 사원마스터v as b (nolock)
									on a.사원코드 = b.사원코드
									--and (b.직책코드 <> 'C00' or (b.직책코드='C00' and isnull(b.수수료지사장여부,'F') IN ('F','') ) )-- 상세리스트는 보여줄때만 지사장 제외 집계는 포함

					left outer join 점포_수수료지사장이력 f (nolock) 
									on d.지사 = f.점포코드 
									and @업적년월 between f.시작년월 and f.종료년월
									and d.사원코드 = f.사원코드

					--inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) as org
					inner join F_ORG_TopDown(@점포코드) as org
									on d.직상점포코드 = org.점포코드

					left outer join (select 사원코드, max(적립율) 적립율 from 지급_유지규정_표준_사원 group by 사원코드) c 
									on a.사원코드 = c.사원코드

					left outer join 수수료마감 e (nolock) on b.점포코드 = e.점포코드 and e.업적월 = a.업적년월

			where	a.업적년월 = @업적년월
			and		b.재직구분 like @n재직구분
			and		a.원장수수료 > 0
			and		f.사원코드 is null

			order by b.지사명,b.사원명
		end -- End of if-else : @사원코드
	end
	else
	begin
		if isnull(@사원코드, '') <> ''
		begin
			select	a.업적년월,a.사원코드,b.사원명,b.재직여부 as 재직구분,d.지사 as 지사코드,d.지사명
					,a.원장수수료,a.전월미환수잔액,a.업적수수료_자동,a.업적수수료_수동,a.유사수당_세금미공제,a.유사수당_세금공제,a.현금시책_세금미공제,a.현금시책_세금공제
					,a.세전기타_자동,a.세전기타_수동,a.수수료계,case when @업적년월 > '201709' then a.수수료계+a.유사수당_세금미공제+a.유사수당_세금공제 else a.수수료계 end as 과표계
					,a.소득세,a.주민세,a.차인지급액,a.세후기타_자동,a.세후기타_수동,isnull(a.세후경비_경리,0) 세후경비_경리, isnull(c.적립율,0) 적립율, isnull(a.적립금,0) 적립금, isnull(a.수기적립금,0) 수기적립금
					,isnull(a.수수료총액,0) 수수료총액
					,a.기지급액,isnull(a.실지급액,0) 실지급액,a.비고, isnull(e.본사마감,'N') 본사마감, isnull(e.지사마감,'N') 지사마감
			from	수수료지급_지사상세 as a (nolock)

					inner join 사원점포변경이력_시점별V as d (nolock) 
								on a.사원코드 = d.사원코드 and @업적년월 between d.시작년월 and d.종료년월

					inner join 사원마스터v as b (nolock)
								on a.사원코드 = b.사원코드
								--and (b.직책코드 <> 'C00' or (b.직책코드='C00' and isnull(b.수수료지사장여부,'F') IN ('F','') ) )-- 상세리스트는 보여줄때만 지사장 제외 집계는 포함
					
					left outer join 점포_수수료지사장이력 f (nolock) 
									on d.지사 = f.점포코드 
									and @업적년월 between f.시작년월 and f.종료년월
									and d.사원코드 = f.사원코드
					
					left outer join (select 사원코드, max(적립율) 적립율 from 지급_유지규정_표준_사원 group by 사원코드) c 
								on a.사원코드 = c.사원코드

					left outer join 수수료마감 e (nolock) on b.점포코드 = e.점포코드 and e.업적월 = a.업적년월

			where   a.업적년월 = @업적년월
			and     a.사원코드 = @사원코드
			and		f.사원코드 is null
		end
		else
		begin
			select 사원코드, max(적립율) 적립율 
			into #적립율
			from 지급_유지규정_표준_사원 
			group by 사원코드

			select  a.업적년월,a.사원코드,b.사원명,b.재직여부 as 재직구분,d.지사 as 지사코드,d.지사명
					,a.원장수수료,a.전월미환수잔액,a.업적수수료_자동,a.업적수수료_수동,a.유사수당_세금미공제,a.유사수당_세금공제,a.현금시책_세금미공제,a.현금시책_세금공제
					,a.세전기타_자동,a.세전기타_수동,a.수수료계,case when @업적년월 > '201709' then a.수수료계+a.유사수당_세금미공제+a.유사수당_세금공제 else a.수수료계 end as 과표계
					,a.소득세,a.주민세,a.차인지급액,a.세후기타_자동,a.세후기타_수동,isnull(a.세후경비_경리,0) 세후경비_경리, isnull(c.적립율,0) 적립율, isnull(a.적립금,0) 적립금, isnull(a.수기적립금,0) 수기적립금
					,isnull(a.수수료총액,0) 수수료총액
					,a.기지급액,isnull(a.실지급액,0) 실지급액,a.비고, isnull(e.본사마감,'N') 본사마감, isnull(e.지사마감,'N') 지사마감
			from	수수료지급_지사상세 as a (nolock)

					inner join 사원점포변경이력_시점별V as d (nolock) 
									on a.사원코드 = d.사원코드 and @업적년월 between d.시작년월 and d.종료년월

					inner join 사원마스터v as b (nolock)
									on a.사원코드 = b.사원코드
									--and (b.직책코드 <> 'C00' or (b.직책코드='C00' and isnull(b.수수료지사장여부,'F') IN ('F','') ) )-- 상세리스트는 보여줄때만 지사장 제외 집계는 포함

					left outer join 점포_수수료지사장이력 f (nolock) 
									on d.지사 = f.점포코드 
									and @업적년월 between f.시작년월 and f.종료년월
									and d.사원코드 = f.사원코드

					--inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) as org
					inner join F_ORG_TopDown(@점포코드) as org
									on d.직상점포코드 = org.점포코드

					left outer join #적립율 c 
									on a.사원코드 = c.사원코드

					left outer join 수수료마감 e (nolock) on b.점포코드 = e.점포코드 and e.업적월 = a.업적년월

			where   a.업적년월 = @업적년월
			and     b.재직구분 like @n재직구분
			and		f.사원코드 is null
			order by b.지사명,b.사원명
		end -- End of if-else : @사원코드
	end -- End of if-else : @YN
END
