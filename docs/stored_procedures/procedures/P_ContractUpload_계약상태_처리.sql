-- =============================================
-- Create Author:	오종민
-- Create date:		2016.11.08
-- Description:		신계약 납입방법 매칭 처리
-- EXEC P_ContractUpload_계약상태_처리 'CT', '0', '20180101','20180104', '20171201','20171231','ISR102', '신계약', 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약상태_처리](
	@구분			varchar(2)	= 'CT'
	, @계약구분		varchar(20)	= '1'	-- 0:접수,1:정산,2:일반
	, @시작일자		varchar(8)	= ''
	, @종료일자		varchar(8)	= ''
    , @계약시작일자	varchar(8)	= ''
	, @계약종료일자	varchar(8)	= ''
	, @보험사코드	varchar(10)	= ''
	, @업로드구분	varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;


	create table #업로드(
	 보험사코드      varchar(10) null, 
	 증권번호        varchar(50) null, 
	 계약상태_원수사 varchar(50) null, 
	 계약상태        varchar(10) null, 
	 계약상세상태    varchar(10) null, 
	 작업일자        varchar(8) null	
	)

	if @구분 = 'CT'  -- 계약상태 처리...
	begin
		select @시작일자		= case when isnull(@시작일자, '')		= '' then '' else @시작일자		end
		select @종료일자		= case when isnull(@종료일자, '')		= '' then '' else @종료일자		end
		select @계약시작일자	= case when isnull(@계약시작일자, '')	= '' then '' else @계약시작일자	end
		select @계약종료일자	= case when isnull(@계약종료일자, '')	= '' then '' else @계약종료일자	end

		if @업로드구분 = '신계약'
		begin
			-- 1. Temp 테이블 집계

			insert into #업로드
			select	보험사코드, 증권번호, 계약상태_원수사, 계약상태, 계약상세상태, 작업일자
			-- into	#계약_장기신계약업로드
			from	신계약마스터 (nolock)
			where	isnull(계약상태, '') = ''
			and		보험사코드	= @보험사코드
			and		case when isnull(@시작일자, '') = '' then '1' else 작업일자 end
			>=
					case when isnull(@시작일자, '') = '' then '1' else @시작일자 end

			and		case when isnull(@종료일자, '') = '' then '1' else 작업일자 end
			<=
					case when isnull(@종료일자, '') = '' then '1' else @종료일자 end

			-- 2. Temp 테이블에 계약상태 Update ,,  미매칭건 남겨둔다...
			update	a
			set		계약상태		= b.계약상태  -- isnull(b.계약상태, 'C01')
			,		계약상세상태	= b.계약상세  --isnull(b.계약상세, '')
			from	#업로드 as a
					left outer join 계약_계약상태값관리 as b (nolock)
					on a.보험사코드 = b.보험사코드
					and a.계약상태_원수사 = b.원수사계약상태
					and b.구분 = '계약'

			-- 3. Temp 테이블에 집계된 것과 동일한 것만 Update 처리
			-- 3-1. 신계약업로드 테이블에 Update
			update	a
			set		계약상태		= b.계약상태
			,		계약상세상태	= b.계약상세상태
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	신계약마스터 as a (nolock)
					inner join #업로드 as b
					on a.보험사코드 = b.보험사코드
					and a.증권번호 = b.증권번호
			where	a.보험사코드 = @보험사코드
			and		isnull(a.계약상태, '') = ''
			and		case when isnull(@시작일자, '') = '' then '1' else a.작업일자 end
			>=
					case when isnull(@시작일자, '') = '' then '1' else @시작일자 end

			and		case when isnull(@종료일자, '') = '' then '1' else a.작업일자 end
			<=
					case when isnull(@종료일자, '') = '' then '1' else @종료일자 end

			-- 3-2. 보유계약 테이블에 Update
			update	a
			set		계약상태		= case	when isnull(b.계약상태, '') = ''
											then
												a.계약상태
											else
												b.계약상태
											end
			,		계약상세상태	= case	when isnull(b.계약상세상태, '') = ''
											then
												a.계약상세상태
											else
												b.계약상세상태
											end
			
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약마스터 as a (nolock)
					inner join #업로드 as b
					on a.보험사코드 = b.보험사코드
					and	a.증권번호 = b.증권번호
		end -- end of if @업로드구분 : '신계약'

		if @업로드구분 = '보유계약'
		begin

			-- 1. Temp 테이블 집계
			insert #업로드
			select	a.보험사코드, a.증권번호, a.계약상태_원수사, G.계약상태, G.계약상세상태, a.작업일자 
			--into	#계약_장기보유계약업로드
			from	계약_장기보유계약업로드 as a (nolock)
					left outer join 계약마스터 as G (nolock)
					on a.보험사코드 = G.보험사코드
					and a.증권번호 = G.증권번호
			where	a.보험사코드 =   @보험사코드
			and		isnull(G.계약상태, '') not in ('C01','C02','C03','C04','C05','C06','C07','C08','C09','C10','C99')
			and		case when isnull(@시작일자, '') = '' then '1' else 작업일자 end
			>=
					case when isnull(@시작일자, '') = '' then '1' else @시작일자 end

			and		case when isnull(@종료일자, '') = '' then '1' else 작업일자 end
			<=
					case when isnull(@종료일자, '') = '' then '1' else @종료일자 end
					 

			-- 2. Temp 테이블에 계약상태 Update
			update	a
			set		계약상태		= b.계약상태
			,		계약상세상태	= b.계약상세
			from	#업로드 as a
					inner join 계약_계약상태값관리 as b (nolock)
					on a.보험사코드 = b.보험사코드
					and a.계약상태_원수사 = b.원수사계약상태
					and b.구분 = '계약'

			-- 3. Temp 테이블에 집계된 것과 동일한 것만 Update 처리
			-- 3-1. 보유계약 테이블에 Update
			update	a
			set		계약상태		= case	when isnull(b.계약상태, '') = ''
											then
												a.계약상태
											else
												b.계약상태
											end
			,		계약상세상태	= case	when isnull(b.계약상세상태, '') = ''
											then
												a.계약상세상태
											else
												b.계약상세상태
											end
			
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약마스터 as a (nolock)
					inner join #업로드 as b
					on a.보험사코드 = b.보험사코드
					and	a.증권번호 = b.증권번호
					 
		end -- end of if @업로드구분 : '보유계약'


		
			

			--계약상태이력 저장
			---------------------------------------------------------------------------------//시작 

				 select a.보험사코드,  a.증권번호, max(a.일련번호) 일련번호 --,a.계약상태, a.계약상세상태 
				   into #tmp_상태이력
				  from 계약상태이력 a(nolock)
				   inner join #업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
				   group by a.보험사코드, a.증권번호 
	   
				   select a.*, b.계약상태, b.계약상세상태, 시작일자
				   into #tmp_상태이력2
				   from #tmp_상태이력 a
					 inner join 계약상태이력 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and a.일련번호 = b.일련번호 
       
			   -- 1. 기존 계약상태이력에,,,, 시작일자 같고, 계약상태값이 틀린경우....
	    
			   select a.보험사코드, a.증권번호, a.일련번호 , b.계약상태, b.계약상세상태
				into #tmp_상태이력2_업데이트자료
				 from #tmp_상태이력2 a
				  inner join #업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
				where a.시작일자 = b.작업일자 
				  and a.계약상태 <> b.계약상태 
		   
				 update a
				    set 계약상태 = b.계약상태, 계약상세상태 = b.계약상세상태 
					  , 수정사원코드 = @등록사원코드, 수정일자 = getdate()
				 from 계약상태이력 a
				   inner join #tmp_상태이력2_업데이트자료 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and a.일련번호 = b.일련번호 

				-- 2.신규 상태이력 생성   ------------------------------------------------------------------------

			   select a.보험사코드, a.증권번호, a.일련번호 , b.계약상태, b.계약상세상태, b.작업일자 , c.계약일자 
				into #tmp_상태이력2_인서트  -- drop table #tmp_상태이력2_인서트
				 from #tmp_상태이력2 a
				  inner join #업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
				  inner join 계약마스터 c(nolock) on a.보험사코드 = a.보험사코드 and a.증권번호 = b.증권번호 
				where a.시작일자 <> b.작업일자 
				  and a.계약상태 <> b.계약상태 

		  
				INSERT INTO 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 계약상태, 계약상세상태, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
				SELECT	보험사코드,증권번호
						,ISNULL( case when 계약상태='C01' then 계약일자 else 작업일자  end, '') AS 시작일자
						,'99991231' AS 종료일자 
						,계약상태
						,계약상세상태  		
						,@등록사원코드 AS 등록사원코드
						,GETDATE()     AS 등록일자
						,@등록사원코드 AS 수정사원코드
						,GETDATE()     AS 수정일자
				FROM	#tmp_상태이력2_인서트	A

	end
END

