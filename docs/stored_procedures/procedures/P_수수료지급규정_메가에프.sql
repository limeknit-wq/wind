
/*
	 select '@'+b.name+' '+case b.xtype when 167 then 'varchar('+convert(varchar(5),b.length)+') = '''','
	                                    when 108 then 'numeric('+convert(varchar(5),b.xprec)+','+convert(varchar(5),b.xscale)+')=0,' end
	   from sysobjects a, syscolumns b
	  where a.name = '수수료지급규정_메가에프'
	    and a.id = b.id

	 select '@'+b.name+','
	   from sysobjects a, syscolumns b
	  where a.name = '수수료지급규정_메가에프'
	    and a.id = b.id


     select * from 수수료지급규정_메가에프
*/

CREATE PROCEDURE [dbo].[P_수수료지급규정_메가에프](
	-- Add the parameters for the stored procedure here
  @구분			AS VARCHAR(1) = 'I'
, @마감월		AS VARCHAR(10) = ''
, @보험사코드	AS VARCHAR(10) = ''
, @상품구분		AS VARCHAR(50) = ''
, @직급			AS VARCHAR(20) = ''
, @시작일자		AS VARCHAR(10) = ''
, @종료일자		AS VARCHAR(10) = ''
, @지급타입		AS VARCHAR(10) = ''
, @SEQ			AS NUMERIC(18, 0) = 0
, @회차1		AS NUMERIC(18, 3) = 0
, @회차2		AS NUMERIC(18, 3) = 0
, @회차3		AS NUMERIC(18, 3) = 0
, @회차4		AS NUMERIC(18, 3) = 0
, @회차5		AS NUMERIC(18, 3) = 0
, @회차6		AS NUMERIC(18, 3) = 0
, @회차7		AS NUMERIC(18, 3) = 0
, @회차8		AS NUMERIC(18, 3) = 0
, @회차9		AS NUMERIC(18, 3) = 0
, @회차10		AS NUMERIC(18, 3) = 0
, @회차11		AS NUMERIC(18, 3) = 0
, @회차12		AS NUMERIC(18, 3) = 0
, @회차13		AS NUMERIC(18, 3) = 0
, @회차14		AS NUMERIC(18, 3) = 0
, @회차15		AS NUMERIC(18, 3) = 0
, @회차16		AS NUMERIC(18, 3) = 0
, @회차17		AS NUMERIC(18, 3) = 0
, @회차18		AS NUMERIC(18, 3) = 0
, @회차19		AS NUMERIC(18, 3) = 0
, @회차20		AS NUMERIC(18, 3) = 0
, @회차21		AS NUMERIC(18, 3) = 0
, @회차22		AS NUMERIC(18, 3) = 0
, @회차23		AS NUMERIC(18, 3) = 0
, @회차24		AS NUMERIC(18, 3) = 0
, @회차25		AS NUMERIC(18, 3) = 0
, @회차26		AS NUMERIC(18, 3) = 0
, @회차27		AS NUMERIC(18, 3) = 0
, @회차28		AS NUMERIC(18, 3) = 0
, @회차29		AS NUMERIC(18, 3) = 0
, @회차30		AS NUMERIC(18, 3) = 0
, @회차31		AS NUMERIC(18, 3) = 0
, @회차32		AS NUMERIC(18, 3) = 0
, @회차33		AS NUMERIC(18, 3) = 0
, @회차34		AS NUMERIC(18, 3) = 0
, @회차35		AS NUMERIC(18, 3) = 0
, @회차36		AS NUMERIC(18, 3) = 0
, @회차37		AS NUMERIC(18, 3) = 0
, @회차38		AS NUMERIC(18, 3) = 0
, @회차39		AS NUMERIC(18, 3) = 0
, @회차40		AS NUMERIC(18, 3) = 0
, @회차41		AS NUMERIC(18, 3) = 0
, @회차42		AS NUMERIC(18, 3) = 0
, @회차43		AS NUMERIC(18, 3) = 0
, @회차44		AS NUMERIC(18, 3) = 0
, @회차45		AS NUMERIC(18, 3) = 0
, @회차46		AS NUMERIC(18, 3) = 0
, @회차47		AS NUMERIC(18, 3) = 0
, @회차48		AS NUMERIC(18, 3) = 0
, @회차49		AS NUMERIC(18, 3) = 0
, @회차50		AS NUMERIC(18, 3) = 0
, @회차51		AS NUMERIC(18, 3) = 0
, @회차52		AS NUMERIC(18, 3) = 0
, @회차53		AS NUMERIC(18, 3) = 0
, @회차54		AS NUMERIC(18, 3) = 0
, @회차55		AS NUMERIC(18, 3) = 0
, @회차56		AS NUMERIC(18, 3) = 0
, @회차57		AS NUMERIC(18, 3) = 0
, @회차58		AS NUMERIC(18, 3) = 0
, @회차59		AS NUMERIC(18, 3) = 0
, @회차60		AS NUMERIC(18, 3) = 0
, @등록사원코드 AS VARCHAR(15) = ''
)	
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'D'
	BEGIN

		DELETE x FROM 수수료지급규정_메가에프 AS x WHERE x.마감월 =  @마감월

	END -- end of IF : D

	IF @구분 = 'I'
	BEGIN
	
	   --Excel 자료에서 공백인 경우 제외
	   if (@보험사코드 = '' and @상품구분 = '' and @직급 = '' and @시작일자 = '' and  @종료일자 = '' and @지급타입 = '') begin
	       return 0
	   end

	   SET @마감월  = LEFT(REPLACE(REPLACE(REPLACE(@마감월,'-',''),'.',''),'/',''),6);

	   declare @nErrMsg varchar(500) = '';

	   IF EXISTS (
            SELECT   1
            FROM   수수료지급규정_메가에프 AS a (NOLOCK)
            WHERE  a.마감월 = @마감월 AND a.보험사코드 = @보험사코드 
					AND a.직급 = @직급 
					AND a.시작일자 = @시작일자 
					AND a.종료일자 = @종료일자
                    AND a.상품구분 = @상품구분
					AND a.지급타입 = @지급타입
       )BEGIN
			set @nErrMsg = '마감월: '+@마감월+', 보험사코드: '+@보험사코드+' 직급: '+@직급+' 시작일자: '+@시작일자+' 종료일자: '+@종료일자+' 지급타입: '+@지급타입+'이 중복되었습니다.'
			RAISERROR(@nErrMsg,16, 1, '', '', '')
			RETURN
       END


		--[지급타입] 칼럼추가(2018.02.05 백성흠)
		INSERT INTO 수수료지급규정_메가에프
		           ( 마감월, 보험사코드, 상품구분, 직급, 시작일자, 종료일자, 지급타입,
					 회차1, 회차2, 회차3, 회차4, 회차5, 회차6, 회차7, 회차8, 회차9, 회차10,
					 회차11,회차12,회차13,회차14,회차15,회차16,회차17,회차18,회차19,회차20,
					 회차21,회차22,회차23,회차24,회차25,회차26,회차27,회차28,회차29,회차30,
					 회차31,회차32,회차33,회차34,회차35,회차36,회차37,회차38,회차39,회차40,
					 회차41,회차42,회차43,회차44,회차45,회차46,회차47,회차48,회차49,회차50,
					 회차51,회차52,회차53,회차54,회차55,회차56,회차57,회차58,회차59,회차60,
					 등록사원코드, 등록일자
					)
		VALUES(		@마감월,@보험사코드,@상품구분,@직급,@시작일자,@종료일자, @지급타입,
					@회차1,@회차2,@회차3,@회차4,@회차5,@회차6,@회차7,@회차8,@회차9,@회차10,
					@회차11,@회차12,@회차13,@회차14,@회차15,@회차16,@회차17,@회차18,@회차19,@회차20,
					@회차21,@회차22,@회차23,@회차24,@회차25,@회차26,@회차27,@회차28,@회차29,@회차30,
					@회차31,@회차32,@회차33,@회차34,@회차35,@회차36,@회차37,@회차38,@회차39,@회차40,
					@회차41,@회차42,@회차43,@회차44,@회차45,@회차46,@회차47,@회차48,@회차49,@회차50,
					@회차51,@회차52,@회차53,@회차54,@회차55,@회차56,@회차57,@회차58,@회차59,@회차60,
					 @등록사원코드, GETDATE()
					 )

	END -- end of IF : I

END
