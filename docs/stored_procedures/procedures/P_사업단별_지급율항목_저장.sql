
-- =============================================
-- Author:		박병섭
-- Create date: 2017.06.02
-- Description:	사업단별 지급율 저장
-- 참고사항
    --1.ING생명 --> 오렌지라이프 명칭변경(2018.09월 백성흠)

-- select * from Pay_한화생명_지급율항목
-- exec P_사업단별_지급율항목_저장 'i', 'ISR101',N'202001',N'0000000004',NULL,N'FC',N'admin',NULL,1,2,3,4
-- exec P_사업단별_지급율항목_저장 'i', 'ISR103',N'200001',N'0000000004',N'종신',N'FC',N'5195',N'admin',100,NULL,NULL,NULL
-- exec P_사업단별_지급율항목_저장 'i', 'ISR101',N'200001',N'0000000004',N'구분1',N'FC',N'1854',N'M000294',100,100,0,0,0
-- =============================================
CREATE proc [dbo].[P_사업단별_지급율항목_저장] 
    @작업구분    char(1), 
    @보험사코드	 varchar(20) = '',
	@업적년월	 varchar(20) = '',	-- 업적년월
	@본부코드	 varchar(20) = '',	-- 본부코드
	@상품구분	 varchar(20) = '',	-- 상품구분
	@구분		 varchar(20) = '',	-- 구분(FC/관리자)
	@SEQ		 bigint		 = 0,	-- 규정 UPDATE에 필요
	@등록자		 varchar(15) = '',
	@Column1	 numeric(18, 3) = 0,	
	@Column2	 numeric(18, 3) = 0,
	@Column3	 numeric(18, 3) = 0,
	@Column4	 numeric(18, 3) = 0,
	@Column5	 numeric(18, 3) = 0,
	@Column6	 numeric(18, 3) = 0,
	@Column7	 numeric(18, 3) = 0,
	@Column8	 numeric(18, 3) = 0,
	@Column9	 numeric(18, 3) = 0,
	@Column10	 numeric(18, 3) = 0
   
	as

SET NOCOUNT ON;

declare @테이블명		as varchar(50)	= ''
,		@보험사명		as varchar(20)	= ''
,		@SQL			VARCHAR(MAX)	= ''
;
 if @작업구분 = 'D'
 begin
	--SELECT @보험사명 = 보험사명 FROM 보험사코드 WHERE 보험사코드 = @보험사코드
	SELECT @보험사명 = LTRIM(RTRIM(STR_RELATION5)) FROM SY_HRCODE (NOLOCK) WHERE CD_CODE = @보험사코드 AND CL_CODE = 'IS01'

	SET @테이블명 = 'Pay_' + @보험사명 + '_지급율항목';

	SET @SQL = 'DELETE FROM ' + @테이블명 + ' WHERE 업적년월 = ''' + @업적년월 
			 + ''' and 본부코드 = ''' + @본부코드 + ''' and 상품구분 = ''' + @상품구분 + ''' and 구분 = ''' + @구분 + ''' ';

	EXEC(@SQL);
 end

 if @작업구분 = 'I'    
    begin

	if @상품구분 is null set @상품구분 = ''
	if isnull(@본부코드,'') = ''
	begin
		RAISERROR('조직정보가 없습니다. 저장 불가!..',16, 1, '', '', '')
		RETURN
	end

		if @보험사코드 = 'ISR107'	--한화생명
		begin
			
			update a set
			 a.모집			 = CONVERT(numeric(18, 3),@Column1)
			,a.생산성보너스  = CONVERT(numeric(18, 3),@Column2)
			,a.생산성가삭감  = CONVERT(numeric(18, 3),@Column3)
			,a.성과보너스    = CONVERT(numeric(18, 3),@Column4)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_한화생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_한화생명_지급율항목(업적년월,본부코드,상품구분,구분
													,모집
													,생산성보너스
													,생산성가삭감
													,성과보너스
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--생산성보너스
						, CONVERT(numeric(18, 3),@Column3)	--생산성가삭감
						, CONVERT(numeric(18, 3),@Column4)	--성과보너스
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR106'	--미래에셋생명
		begin
			update a set
			a.성과			= CONVERT(numeric(18, 3),@Column1)
			,a.우수GA		= CONVERT(numeric(18, 3),@Column2)
			,a.GA관리		= CONVERT(numeric(18, 3),@Column3)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_미래에셋생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_미래에셋생명_지급율항목(업적년월,본부코드,상품구분,구분
														,성과
														,우수GA
														,GA관리
														,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--성과
						, CONVERT(numeric(18, 3),@Column2)	--우수GA
						, CONVERT(numeric(18, 3),@Column3)	--GA관리
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR102'	--동부생명(구)  --> DB생명(신)
		begin
			update a set
			a.모집				= CONVERT(numeric(18, 3),@Column1)
			,a.판매촉진			= CONVERT(numeric(18, 3),@Column2)
			,a.판매촉진가삭감	= CONVERT(numeric(18, 3),@Column3)
			,a.성과보너스		= CONVERT(numeric(18, 3),@Column4)
			,a.성과보너스가삭감	= CONVERT(numeric(18, 3),@Column5)
			,a.사무지원			= CONVERT(numeric(18, 3),@Column6)
			,a.수정자			= @등록자
			,a.수정일자			= getdate()
			from Pay_DB생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_DB생명_지급율항목(업적년월,본부코드,상품구분,구분
													,모집
													,판매촉진
													,판매촉진가삭감
													,성과보너스
													,성과보너스가삭감
													,사무지원
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--판매촉진
						, CONVERT(numeric(18, 3),@Column3)	--판매촉진가삭감
						, CONVERT(numeric(18, 3),@Column4)	--성과보너스
						, CONVERT(numeric(18, 3),@Column5)	--성과보너스가삭감
						, CONVERT(numeric(18, 3),@Column6)	--사무지원						
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR103'	--동양생명
		begin
			update a set
			a.모집			= CONVERT(numeric(18, 3),@Column1)
			,a.성과			= CONVERT(numeric(18, 3),@Column2)
			,a.성과가삭감	= CONVERT(numeric(18, 3),@Column3)
			,a.운영지원		= CONVERT(numeric(18, 3),@Column4)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_동양생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_동양생명_지급율항목(업적년월,본부코드,상품구분,구분
													,모집
													,성과
													,성과가삭감
													,운영지원
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--성과
						, CONVERT(numeric(18, 3),@Column3)	--성과가삭감
						, CONVERT(numeric(18, 3),@Column4)	--운영지원
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR111'	--신한생명 
		--불판가삭감 항목이 3월업적부터 추가되고 
		--보장우대 및 파트너커미션은 사용안함 (2018.04.18 추가완료 정경윤)
		begin
			update a set
			 a.모집				= CONVERT(numeric(18, 3),@Column1)
			,a.성과				= CONVERT(numeric(18, 3),@Column2)
			,a.불판가삭감		= CONVERT(numeric(18, 3),@Column3)
			,a.보장우대			= CONVERT(numeric(18, 3),@Column4)
			,a.파트너커미션		= CONVERT(numeric(18, 3),@Column5)
			,a.수정자			= @등록자
			,a.수정일자			= getdate()
			from Pay_신한생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_신한생명_지급율항목(업적년월,본부코드,상품구분,구분
													,모집
													,성과
													,불판가삭감
													,보장우대
													,파트너커미션
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--성과
						, CONVERT(numeric(18, 3),@Column3)	--불판가삭감 
						, CONVERT(numeric(18, 3),@Column4)	--보장우대 --3월부터 
						, CONVERT(numeric(18, 3),@Column5)	--파트너커미션
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR108'	--삼성생명
		begin
			update a set
			a.모집			= CONVERT(numeric(18, 3),@Column1)
			,a.성과			= CONVERT(numeric(18, 3),@Column2)
			,a.성과가삭감	= CONVERT(numeric(18, 3),@Column3)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_삼성생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_삼성생명_지급율항목(업적년월,본부코드,상품구분,구분
													,모집
													,성과
													,성과가삭감
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--성과
						, CONVERT(numeric(18, 3),@Column3)	--성과가삭감
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR101'	--교보생명
		begin
			update a set
			a.VI					=  CONVERT(numeric(10, 3),@Column1)
			,a.모집					=  CONVERT(numeric(18, 3),@Column2)
			,a.성과					=  CONVERT(numeric(18, 3),@Column3)
			,a.운영커미션			=  CONVERT(numeric(18, 3),@Column4)
			,a.운영커미션가삭감		=  CONVERT(numeric(18, 3),@Column5)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_교보생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_교보생명_지급율항목(업적년월,본부코드,상품구분,구분
													,VI
													,모집
													,성과
													,운영커미션
													,운영커미션가삭감
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(10, 3),@Column1)	--VI
						, CONVERT(numeric(18, 3),@Column2)	--모집
						, CONVERT(numeric(18, 3),@Column3)	--성과
						, CONVERT(numeric(18, 3),@Column4)	--운영커미션
						, CONVERT(numeric(18, 3),@Column5)	--운영커미션가삭감
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR105'	--KDB생명
		begin
			update a set
			a.모집				= CONVERT(numeric(18, 3),@Column1)
			,a.성과				= CONVERT(numeric(18, 3),@Column2)
			,a.보장판매			= CONVERT(numeric(18, 3),@Column3)
			,a.사무지원			= CONVERT(numeric(18, 3),@Column4)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_KDB생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_KDB생명_지급율항목(업적년월,본부코드,상품구분,구분
													,모집
													,성과
													,보장판매
													,사무지원
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--성과
						, CONVERT(numeric(18, 3),@Column3)	--보장판매
						, CONVERT(numeric(18, 3),@Column4)	--사무지원
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR112'	--메트라이프생명
		begin
			update a set
			a.BC			= CONVERT(numeric(18, 3),@Column1)
			,a.PB			= CONVERT(numeric(18, 3),@Column2)
			,a.OA			= CONVERT(numeric(18, 3),@Column3)
			,a.유지우대PC	= CONVERT(numeric(18, 3),@Column4)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_메트라이프_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_메트라이프_지급율항목(업적년월,본부코드,상품구분,구분
														,BC
														,PB
														,OA
														,유지우대PC
														,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--BC
						, CONVERT(numeric(18, 3),@Column2)	--PB
						, CONVERT(numeric(18, 3),@Column3)	--OA
						, CONVERT(numeric(18, 3),@Column4)	--유지우대PC
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR109'	--AIA생명
		begin
			update a set
			a.모집			= CONVERT(numeric(18, 3),@Column1)
			,a.성과보너스	= CONVERT(numeric(18, 3),@Column2)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_AIA생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_AIA생명_지급율항목(업적년월,본부코드,상품구분,구분
														,모집
														,성과보너스
														,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--성과보너스
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR115'	--PCA생명
		begin
			update a set
			a.BC			= CONVERT(numeric(18, 3),@Column1)
			,a.[IS]			= CONVERT(numeric(18, 3),@Column2)
			,a.GAI			= CONVERT(numeric(18, 3),@Column3)
			,a.PB			= CONVERT(numeric(18, 3),@Column4)
			,a.PMB			= CONVERT(numeric(18, 3),@Column5)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_PCA생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_PCA생명_지급율항목(업적년월,본부코드,상품구분,구분
													,BC
													,[IS]
													,GAI
													,PB
													,PMB
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)		--BC
						, CONVERT(numeric(18, 3),@Column2)		--[IS]
						, CONVERT(numeric(18, 3),@Column3)		--GAI
						, CONVERT(numeric(18, 3),@Column4)		--PB
						, CONVERT(numeric(18, 3),@Column5)		--PMB
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR104'	--흥국생명
		begin
			update a set
			a.성과			= CONVERT(numeric(18, 3),@Column1)
			,a.성과가삭감	= CONVERT(numeric(18, 3),@Column2)
			,a.변액판매		= CONVERT(numeric(18, 3),@Column3)
			,a.운영지원		= CONVERT(numeric(18, 3),@Column4)
			,a.수정자	    = @등록자
			,a.수정일자		= getdate()
			from Pay_흥국생명_지급율항목 a
			where a.업적년월 = @업적년월
			and   a.본부코드 = @본부코드
			and   a.상품구분 = @상품구분
			and   a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_흥국생명_지급율항목(업적년월,본부코드,상품구분,구분
													,성과
													,성과가삭감
													,변액판매
													,운영지원
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--성과
						, CONVERT(numeric(18, 3),@Column2)	--성과가삭감
						, CONVERT(numeric(18, 3),@Column3)	--변액판매
						, CONVERT(numeric(18, 3),@Column4)	--운영지원
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR114'	--라이나생명
		begin
			update a set
			a.모집			= CONVERT(numeric(18, 3),@Column1)
			,a.성과			= CONVERT(numeric(18, 3),@Column2)
			,a.유지성과		= CONVERT(numeric(18, 3),@Column3)
			,a.사무지원		= CONVERT(numeric(18, 3),@Column4)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_라이나생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_라이나생명_지급율항목(업적년월,본부코드,상품구분,구분
														,모집
														,성과
														,유지성과
														,사무지원
														,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--성과
						, CONVERT(numeric(18, 3),@Column3)	--유지성과
						, CONVERT(numeric(18, 3),@Column4)	--사무지원
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR110'	--ABL생명 (구.알리안츠생명)
		begin
			update a set
			a.모집				= CONVERT(numeric(18, 3),@Column1)
			,a.성과				= CONVERT(numeric(18, 3),@Column2)
			,a.사무지원			= CONVERT(numeric(18, 3),@Column3)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_ABL생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_ABL생명_지급율항목(업적년월,본부코드,상품구분,구분
														,모집
														,성과
														,사무지원
														,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)		--모집
						, CONVERT(numeric(18, 3),@Column2)		--성과
						, CONVERT(numeric(18, 3),@Column3)		--사무지원
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR116'	--NH생명
		begin
			update a set
			a.모집				= CONVERT(numeric(18, 3),@Column1)
			,a.성과				= CONVERT(numeric(18, 3),@Column2)
			,a.운영지원			= CONVERT(numeric(18, 3),@Column3)
			,a.효율수수료		= CONVERT(numeric(18, 3),@Column4)
			,a.우수생산성		= CONVERT(numeric(18, 3),@Column5)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_NH생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_NH생명_지급율항목(업적년월,본부코드,상품구분,구분
													,모집
													,성과
													,운영지원
													,효율수수료
													,우수생산성
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)		--모집
						, CONVERT(numeric(18, 3),@Column2)		--성과
						, CONVERT(numeric(18, 3),@Column3)		--운영지원
						, CONVERT(numeric(18, 3),@Column4)		--효율수수료
						, CONVERT(numeric(18, 3),@Column5)		--우수생산성
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR117'	--현대라이프생명
		begin
			update a set
			a.모집			= CONVERT(numeric(18, 3),@Column1)
			,a.효율커미션	= CONVERT(numeric(18, 3),@Column2)
			,a.보장우대		= CONVERT(numeric(18, 3),@Column3)
			,a.운영지원		= CONVERT(numeric(18, 3),@Column4)
			,a.임차지원		= CONVERT(numeric(18, 3),@Column5)
			,a.수정자	    = @등록자
			,a.수정일자		= getdate()
			from Pay_현대라이프_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_현대라이프_지급율항목(업적년월,본부코드,상품구분,구분
														,모집
														,효율커미션
														,보장우대
														,운영지원
														,임차지원
														,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--효율커미션
						, CONVERT(numeric(18, 3),@Column3)	--보장우대
						, CONVERT(numeric(18, 3),@Column4)	--운영지원
						, CONVERT(numeric(18, 3),@Column5)	--임차지원
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR113'	--DGB생명
		begin
			update a set
			a.성과			= CONVERT(numeric(18, 3),@Column1)
			,a.성과가삭감   = CONVERT(numeric(18, 3),@Column2)
			,a.임차지원		= CONVERT(numeric(18, 3),@Column3)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_DGB생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_DGB생명_지급율항목(업적년월,본부코드,상품구분,구분
													,성과
													,성과가삭감
													,임차지원
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--성과
						, CONVERT(numeric(18, 3),@Column2)	--성과가삭감
						, CONVERT(numeric(18, 3),@Column3)	--임차지원
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR119'	--KB생명
		begin
			update a set
			a.BC			= CONVERT(numeric(18, 3),@Column1)
			,a.PC			= CONVERT(numeric(18, 3),@Column2)
			,a.PC불판율	    = CONVERT(numeric(18, 3),@Column3)
			,a.PInPB		= CONVERT(numeric(18, 3),@Column4)
			,a.OA			= CONVERT(numeric(18, 3),@Column5)
			,a.OA가삭감		= CONVERT(numeric(18, 3),@Column6)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_KB생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_KB생명_지급율항목(업적년월,본부코드,상품구분,구분
													,BC
													,PC
													,PC불판율
													,PInPB
													,OA
													,OA가삭감
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--BC
						, CONVERT(numeric(18, 3),@Column2)	--PC
						, CONVERT(numeric(18, 3),@Column3)	--PC불판율
						, CONVERT(numeric(18, 3),@Column4)	--PInPB
						, CONVERT(numeric(18, 3),@Column5)	--OA
						, CONVERT(numeric(18, 3),@Column6)	--OA가삭감
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR118'	--오렌지라이프(구.ING생명) : 2018.09.07 변경작업
		begin
			update a set
			a.모집				= CONVERT(numeric(18, 3),@Column1)
			,a.생산성보너스		= CONVERT(numeric(18, 3),@Column2)
			,a.운영수수료		= CONVERT(numeric(18, 3),@Column3)
			,a.파트너쉽보너스	= CONVERT(numeric(18, 3),@Column4)
			,a.수정자			= @등록자
			,a.수정일자			= getdate()
			from Pay_오렌지라이프_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_오렌지라이프_지급율항목(업적년월,본부코드,상품구분,구분
													,모집
													,생산성보너스
													,운영수수료
													,파트너쉽보너스
													,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--생산성보너스
						, CONVERT(numeric(18, 3),@Column3)	--운영수수료
						, CONVERT(numeric(18, 3),@Column4)	--파트너쉽보너스
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		if @보험사코드 = 'ISR121'	--푸르덴셜생명
		begin
			update a set
			a.모집			= CONVERT(numeric(18, 3),@Column1)
			,a.PB			= CONVERT(numeric(18, 3),@Column2)
			,a.[PI]			= CONVERT(numeric(18, 3),@Column3)
			,a.OA			= CONVERT(numeric(18, 3),@Column4)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_푸르덴셜생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_푸르덴셜생명_지급율항목(업적년월,본부코드,상품구분,구분
														,모집
														,PB
														,[PI]
														,OA
														,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--PB
						, CONVERT(numeric(18, 3),@Column3)	--[PI]
						, CONVERT(numeric(18, 3),@Column4)	--OA
						, @등록자, getdate(), @등록자, getdate() )
			end
		end

		--처브라이프생명(ISR120)
		-------------------------------------------------------------------//시작
		if @보험사코드 = 'ISR120'	--처브라이프생명
		begin
			update a set
			a.모집			  = CONVERT(numeric(18, 3),@Column1)
			,a.PnP			  = CONVERT(numeric(18, 3),@Column2)
			,a.PnP가삭감	  = CONVERT(numeric(18, 3),@Column3)
			,a.OA			  = CONVERT(numeric(18, 3),@Column4)
			,a.파트너쉽지급율 = CONVERT(numeric(18, 3),@Column5)    --2018.02월 업적분부터 적용(※2018.03.02 백성흠)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_처브라이프생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_처브라이프생명_지급율항목(업적년월,본부코드,상품구분,구분
															,모집
															,PnP
															,PnP가삭감
															,OA
															,파트너쉽지급율
															,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--PnP
						, CONVERT(numeric(18, 3),@Column3)	--PnP가삭감
						, CONVERT(numeric(18, 3),@Column4)	--OA
						, CONVERT(numeric(18, 3),@Column5)	--파트너쉽지급율
						, @등록자, getdate(), @등록자, getdate() )
			end
		end
		-------------------------------------------------------------------// 처브라이프 끝		

		--휴먼라이프(ISR125) : 2018.03.12 추가 정경윤
		-------------------------------------------------------------------//시작
		if @보험사코드 = 'ISR125'	--휴먼라이프
		begin
			update a set
			 a.성과			 = CONVERT(numeric(18, 3),@Column1)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_휴먼라이프_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_휴먼라이프_지급율항목(업적년월,본부코드,상품구분,구분
															,성과
															,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--성과
						, @등록자, getdate(), @등록자, getdate() )
			end
		end
		-------------------------------------------------------------------//휴먼라이프  끝	
		

		--카디프생명(ISR124) : 20180823
		-------------------------------------------------------------------//시작
		if @보험사코드 = 'ISR124'	--카디프생명
		begin
			update a set
			 a.모집수수료	 = CONVERT(numeric(18, 3),@Column1)
			,a.보너스수수료	 = CONVERT(numeric(18, 3),@Column2)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_카디프생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_카디프생명_지급율항목(업적년월,본부코드,상품구분,구분
															,모집수수료, 보너스수수료
															,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)
						, CONVERT(numeric(18, 3),@Column2)
						, @등록자, getdate(), @등록자, getdate() )
			end
		end
		-------------------------------------------------------------------//카디프생명  끝	
		
		--IBK연금(ISR122) : 2018.03.12 추가 정경윤
		-------------------------------------------------------------------//시작
		if @보험사코드 = 'ISR122'	--휴먼라이프
		begin
			update a set
			 a.모집			 = CONVERT(numeric(18, 3),@Column1)
			, a.성과		= CONVERT(numeric(18, 3),@Column2)
			, a.유지		= CONVERT(numeric(18, 3),@Column3)
			, a.운영		= CONVERT(numeric(18, 3),@Column4)
			, a.신계약관리	 = CONVERT(numeric(18, 3),@Column5)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_IBK연금_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_IBK연금_지급율항목(업적년월,본부코드,상품구분,구분
															,모집
															,성과
															,유지
															,운영
															,신계약관리
															,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, CONVERT(numeric(18, 3),@Column2)	--성과
						, CONVERT(numeric(18, 3),@Column3)	--유지
						, CONVERT(numeric(18, 3),@Column4)	--운영
						, CONVERT(numeric(18, 3),@Column5)	--신계약관리
						, @등록자, getdate(), @등록자, getdate() )
			end
		end
		-------------------------------------------------------------------//휴먼라이프  끝	


        --IBK연금(ISR126) : 2023-08-28, 하나생명추가
		-------------------------------------------------------------------//시작
		if @보험사코드 = 'ISR126'	--하나생명
		begin
			update a set
			 a.모집			 = CONVERT(numeric(18, 3),@Column1)
			,a.수정자	     = @등록자
			,a.수정일자		 = getdate()
			from Pay_하나생명_지급율항목 a
			where a.업적년월 = @업적년월
			and  a.본부코드 = @본부코드
			and  a.상품구분 = @상품구분
			and  a.구분     = @구분

			if @@ROWCOUNT = 0 
			begin
				insert into Pay_하나생명_지급율항목(업적년월,본부코드,상품구분,구분
															,모집
															,등록자,시스템일자,수정자,수정일자)
				values ( @업적년월, @본부코드, @상품구분, @구분
						, CONVERT(numeric(18, 3),@Column1)	--모집
						, @등록자, getdate(), @등록자, getdate() )
			end
		end
		-------------------------------------------------------------------//휴먼라이프  끝	


		DECLARE  @결과율	NUMERIC(18,3) = 0;

		
		EXEC P_보험사별지급율항목_초회지급율계산 @업적년월,@본부코드,@보험사코드,@상품구분,@구분,@결과율 OUTPUT

		-- 2020.01.16 손혜진 추가
		IF @구분 = 'FC'
		BEGIN
		
			UPDATE	A
			SET		A.초회수수료율 = @결과율
					,A.수정자 = @등록자
					,A.수정일자 = GETDATE()
			FROM	지급_유지규정_표준 A (NOLOCK)
			WHERE	SEQ = @SEQ
		END
		
		IF @구분 = '관리자'
		BEGIN
			UPDATE	A
			SET		A.관리자조정율 = @결과율
					,A.수정자 = @등록자
					,A.수정일자 = GETDATE()
			FROM	지급_유지규정_표준 A (NOLOCK)
			WHERE	SEQ = @SEQ
		END
	end	 
	