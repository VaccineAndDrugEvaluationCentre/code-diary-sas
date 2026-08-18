/* source/code_diary.sas's %read_file_lines macro, included verbatim, called against
   the repo's own demo/project_script.sas -- the exact file %code_diary's own demo
   (demo/generate_documentation.sas) documents. %read_file_lines is the macro
   %read_through_includes calls internally to slurp each source file into a
   (script_no, line_no, source_line) style dataset before the comment-extraction
   passes run over it.

   demo/project_script.sas is materialized into WORK from its own repo content
   (written out via PUT statements, since only script text -- no data files -- is
   uploaded to Jenner) and then fed to %read_file_lines() exactly as
   %read_through_includes does at its own call site. len_line is set to the same
   1023 %code_diary uses (normally a global %let set inside %code_diary's own body;
   %read_file_lines relies on it existing, so it's set here to match). */

%macro read_file_lines(
	_input_file = ,
	_output_ds =
);

	data &_output_ds.;
		length source_line $&len_line.;

		infile "&_input_file.";
		input;

		line_no = _N_;
		source_line = compress(_infile_,,'c');

	run;

%mend;

%let len_line = 1023;
%let workpath = %sysfunc(pathname(work));
%let main_file_path = "&workpath./project_script.sas";
filename mainf &main_file_path.;

data _null_;
  file mainf;
  put '/*';
  put 'Just a regular block comment, should not be parsed ';
  put '*/';
  put '';
  put '** Test comment with special characters:"`&;';
  put '';
  put '/* Inline block comment */';
  put '';
  put '/*';
  put 'Block comments';
  put '**@test Code Diary comment inside block comments;';
  put '*/';
  put '';
  put '**Example of a comment without keyword;';
  put '';
  put '/**@test Same line Code Diary block comment A*/';
  put '';
  put '/**@test Same line Code Diary block comment B';
  put '*/';
  put '';
  put '/**';
  put '@test Same line Code Diary block comment C*/';
  put '';
  put '**';
  put '@test Different line Code Diary line comment A';
  put ';';
  put '';
  put '**@test Different line Code Diary line comment B';
  put ';';
  put '';
  put '**';
  put '@test Different line Code Diary line comment C;';
  put '';
  put 'data /**@test A tricky Code Diary';
  put '  comment*/ _null_;';
  put '  var_one = 1; **@test A Code Diary comment after code (not supported);';
  put 'run;';
  put '';
  put '/**';
  put '@excl.person Exclude Martians from analysis';
  put '@excl.person Exclude terrestrial gods.';
  put '*/';
  put '';
  put '* Some code;';
  put '%put Executing project_script.sas;';
  put '';
  put '**@excl.time Exclude any record before 1960;';
  put '';
  put '* Some code;';
  put '';
  put '/**';
  put '@stat Use the fanciest order of tests';
  put '1. The Atlantic test procedures';
  put '2. The Pacific test procedures';
  put '3. The Arctic test procedures';
  put '*/';
  put '';
  put '* Some code;';
  put '';
  put '**@stat We use alpha=0.05 in all tests;';
  put '';
  put '* Some code;';
  put '';
  put '**@todo Insert this code from reference Qwerty (Nature, 2345);';
  put '';
  put '';
  put '**@analysis Use the Milkyway default analysis for grouping of people;';
  put '**The Milkyway has stars, this is a test for a single-line two star that is appended to the above in markdown / HTML;';
  put '';
  put '**@regex Essential definitions for the text-parsing regex.;';
  put '* Additional code that defines a number of useful regexes; * the above two-star line should be parsed;';
  put '* but these single asterix lines should *not* be parsed *nor* appear;';
  put '';
  put '**@test Longer, multiple line comment test;';
  put '**This is an example of a multiple-line two star SAS comment over multiple lines';
  put '  as a single consecutive comment, it is terminated only';
  put '  by the semicolon;';
  put '';
  put '* Sample code here; ';
  put 'data _null_;';
  put '  set _null_;';
  put 'run;';
run;

%read_file_lines(
	_input_file = &workpath./project_script.sas,
	_output_ds = work.script_lines
);

proc print data=work.script_lines;
	var line_no source_line;
run;
