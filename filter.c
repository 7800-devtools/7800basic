// Provided under the GPL v2 license. See the included LICENSE.txt for details.

/*
     7800filter
	filters out the huge dasm "Unresolved Symbols" list, which is useless
	for us since all of the optional language features own several
	harmless unresolved symbols.
	We now use a dasm that complains about the exact symbols that caused
	the assembly to be unresolvable.

	With "-r NAME.bas" it also finishes the build report NAME.bas.report.txt
	that 7800basic started: it adds the variables' addresses from the symbol
	file, and the ROM space and capacity figures that dasm reports.
*/

#define BUFSIZE 4096

#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void  dasm_error_glue(char *linebuffer);
void  report_basic_line_from_asm(char *asm_filename, long int asm_line_number, char *asm_code);
void  removeCR(char *string);
void  collect_space(char *linebuffer);
void  finish_report(char *basicname);

#define MAXSPACE 128
char spacelabel[MAXSPACE][100];
char spacevalue[MAXSPACE][100];
int numspace = 0;
int asmfailed = 0;

int main (int argc, char **argv)
{
    char linebuffer[BUFSIZE];
    char *basicname = NULL;
    int t, match = 0;
    if ((argc > 2) && (strcmp (argv[1], "-r") == 0))
        basicname = argv[2];
    while (fgets (linebuffer, BUFSIZE, stdin) != NULL)
    {
        if (strncmp(linebuffer,"--- Unresolved Symbol List", 26) == 0)
	{
    		match = 1;
		continue;
	}
        if ((strncmp(linebuffer,"--- ", 4) == 0) && (strstr(linebuffer,"Unresolved Symbols")!=NULL))
	{
    		match = 0;
		continue;
	}
	if (match == 1)
		continue;
	fputs (linebuffer, stdout);
        dasm_error_glue(linebuffer);
        if (basicname != NULL)
            collect_space(linebuffer);
    }
    if (basicname != NULL)
        finish_report(basicname);
    return (0);
}

void note_space(char *label, char *value)
{
    int t;
    // dasm can echo a figure on more than one pass; keep the last
    for (t = 0; t < numspace; t++)
        if (strcmp (spacelabel[t], label) == 0)
            break;
    if (t == MAXSPACE)
        return;
    if (t == numspace)
        numspace++;
    strncpy (spacelabel[t], label, 99);
    spacelabel[t][99] = 0;
    strncpy (spacevalue[t], value, 99);
    spacevalue[t][99] = 0;
}

void collect_space(char *linebuffer)
{
    char line[BUFSIZE];
    char label[100], value[100];
    char *p;
    long int n;

    strncpy (line, linebuffer, BUFSIZE - 1);
    line[BUFSIZE - 1] = 0;
    removeCR (line);
    if ((strstr (line, "Fatal assembly error") != NULL) || (strstr (line, ": error: ") != NULL))
        asmfailed = 1;

    // "   1234 bytes of ROM space left in the main area of bank 1."
    p = strstr (line, " bytes of ROM space left in ");
    if ((p != NULL) && (sscanf (line, "%ld", &n) == 1))
    {
        p = p + strlen (" bytes of ROM space left in ");
        if (strncmp (p, "the ", 4) == 0)
            p = p + 4;
        strncpy (label, p, 99);
        label[99] = 0;
        if ((strlen (label) > 0) && (label[strlen (label) - 1] == '.'))
            label[strlen (label) - 1] = 0;
        snprintf (value, 100, "%ld bytes", n);
        note_space (label, value);
        return;
    }
    p = strstr (line, " bytes left in the 7800basic reserved area");
    if ((p != NULL) && (sscanf (line, "%ld", &n) == 1))
    {
        snprintf (value, 100, "%ld bytes", n);
        note_space ("7800basic reserved area", value);
        return;
    }
    p = strstr (line, "allowing");
    if ((p != NULL) && (strstr (line, "display objects per zone") != NULL))
    {
        snprintf (value, 100, "%ld", atol (p + 8));
        note_space ("display objects per zone", value);
        return;
    }
    p = strstr (line, "stack allowance:");
    if (p != NULL)
    {
        snprintf (value, 100, "%ld nested subroutines", atol (p + 16));
        note_space ("stack depth", value);
        return;
    }
    p = strstr (line, " module is using");
    if ((p != NULL) && (strstr (line, "bytes of ram") != NULL))
    {
        snprintf (value, 100, "%ld bytes", atol (p + 16));
        note_space ("rmtplayer RAM used", value);
        return;
    }
}

int lookup_symbol(char *symbolfile, char *name, char *value)
{
    // finds name in a dasm symbol file ("name   00e6   (R )"), and gives its value as $hex
    FILE *symbols;
    char line[BUFSIZE], symname[BUFSIZE], symvalue[BUFSIZE];
    symbols = fopen (symbolfile, "r");
    if (symbols == NULL)
        return 0;
    while (fgets (line, BUFSIZE, symbols) != NULL)
    {
        if ((sscanf (line, "%s %s", symname, symvalue) == 2) && (strcmp (symname, name) == 0))
        {
            snprintf (value, 20, "$%s", symvalue);
            fclose (symbols);
            return 1;
        }
    }
    fclose (symbols);
    return 0;
}

void finish_report(char *basicname)
{
    char reportname[BUFSIZE], symbolfile[BUFSIZE];
    char line[BUFSIZE], name[BUFSIZE], value[20];
    char *contents;
    long int size;
    int t, invariables = 0;
    FILE *report;

    snprintf (reportname, BUFSIZE, "%s.report.txt", basicname);
    snprintf (symbolfile, BUFSIZE, "%s.symbol.txt", basicname);

    // read the compiler's part of the report...
    report = fopen (reportname, "rb");
    if (report == NULL)
        return; // a 7800basic without build reports
    fseek (report, 0, SEEK_END);
    size = ftell (report);
    fseek (report, 0, SEEK_SET);
    contents = malloc (size + 1);
    if (contents == NULL)
    {
        fclose (report);
        return;
    }
    size = fread (contents, 1, size, report);
    contents[size] = 0;
    fclose (report);

    // ...and write it back with the variables' addresses, and the space left
    report = fopen (reportname, "w");
    if (report == NULL)
    {
        free (contents);
        return;
    }
    for (t = 0; t < size;)
    {
        int len = strcspn (contents + t, "\n");
        if (len > BUFSIZE - 1)
            len = BUFSIZE - 1;
        memcpy (line, contents + t, len);
        line[len] = 0;
        t = t + len + 1;
        removeCR (line);
        if (line[0] == '[')
            invariables = (strcmp (line, "[variables]") == 0);
        if (invariables && (sscanf (line, "%s =", name) == 1) && (strchr (line, '=') != NULL) &&
            (!asmfailed) && lookup_symbol (symbolfile, name, value))
            fprintf (report, "%s  (%s)\n", line, value);
        else
            fprintf (report, "%s\n", line);
    }
    free (contents);

    fprintf (report, "\n[space left]\n");
    if (asmfailed)
        fprintf (report, "assembly failed: no ROM was built\n");
    // ROM areas first (they end in "bytes" and aren't RAM), then the capacity figures
    for (t = 0; (!asmfailed) && (t < numspace); t++)
        if ((strstr (spacevalue[t], "bytes") != NULL) && (strstr (spacelabel[t], "RAM") == NULL))
            fprintf (report, "%s: %s\n", spacelabel[t], spacevalue[t]);
    for (t = 0; (!asmfailed) && (t < numspace); t++)
        if ((strstr (spacevalue[t], "bytes") == NULL) || (strstr (spacelabel[t], "RAM") != NULL))
            fprintf (report, "%s: %s\n", spacelabel[t], spacevalue[t]);
    fclose (report);
}

void dasm_error_glue(char *linebuffer)
{
    char *mnemonic_error = NULL;
    char *asm_filename = NULL;
    char *asm_line_number_str = NULL;
    char *asm_code = NULL;
    char *temp_point = NULL;
    long int asm_line_number = -1;

    if (linebuffer == NULL)
        return;
    mnemonic_error = strstr (linebuffer, "error: Unknown Mnemonic"); 
    if (mnemonic_error == NULL)
        return;

    removeCR(linebuffer);


    // we're going to try to open the reported assembly file and figure
    // out the nearest problem basic line. if we run into any syntax
    // issues along the way we'll just abort the attempt.

    // here's sample syntax of the dasm error, for reference:
    // mygame.bas.asm (1696): error: Unknown Mnemonic 'lda FooBar'.

    // ** 1. Get the offending assembly line string and clean it up...
    asm_code = strchr(linebuffer,'\'');
    if (asm_code == NULL)
        return;
    asm_code++; // skip the first quote
    temp_point = strchr(asm_code,'\'');
    if (temp_point == NULL)
        return;
    *temp_point = 0; // end the string as the second quote

    // ** 2. Get our assembly line number
    // ** a. find the string data and make it look like a regular C string...
    asm_line_number_str = strchr(linebuffer,'(');
    if (asm_line_number_str == NULL)
        return;
    asm_line_number_str++; // skip the '('
    temp_point = strchr(asm_line_number_str,')');
    if (temp_point == NULL)
        return;
    *temp_point = 0;
    // ** b. convert the string to a long value, with sanity checking...
    asm_line_number = atol (asm_line_number_str);        
    if ((asm_line_number == 0) && (strcmp(asm_line_number_str,"0")!=0))
        return;
    if (asm_line_number < 0)
        return;

    // ** 3. Get our assembly file name
    // ** a. to allow for spaces in our file name, we need to use the 
    //       '(###)' line number string as the name delimiter 
    temp_point = strchr(linebuffer,'(');
    if (temp_point == NULL)
        return; // shouldn't be possible, but better to be safe...
    if (temp_point == linebuffer)
        return; // leave if somehow the assembly filename was omitted!
    temp_point--; 
    *temp_point = 0;
    asm_filename = linebuffer;

    // We have everything we need to try and figure out the basic line
    // that generated the error...
    report_basic_line_from_asm(asm_filename, asm_line_number, asm_code);

}

void  report_basic_line_from_asm(char *asm_filename, long int asm_line_number, char *asm_code)
{
    long int t;
    char linebuffer[BUFSIZE];
    char line_save_str [BUFSIZE];
    FILE *asm_filehandle      = NULL;
    char *temp_point          = NULL;
    char *bas_line_str        = NULL;
    char *bas_str             = NULL;
    long int last_tagged_line = -1;
    long int line_save_long   = -1;
    char last_basic_line      = -1;


    // quick sanity check
    if (asm_filename == NULL)
        return;
    if (asm_line_number < 0)
        return;

    asm_filehandle = fopen (asm_filename, "rb");
    if (asm_filehandle == NULL)
        return;

    t=0;
    while (fgets (linebuffer, BUFSIZE, asm_filehandle) != NULL)
    {
        removeCR(linebuffer);
        t++;

        // take note of embedded BASIC line numbers...
        // sample line with embedded line number:  .L02 ;;line 3;; bar = foo
        bas_line_str = strstr(linebuffer, ";;line ");
        if (bas_line_str != NULL)
        {
            bas_line_str = bas_line_str + 7;
            temp_point = strstr(bas_line_str, ";;");
            if (temp_point == NULL)
                continue; // malformed line
            *temp_point = 0;
            if (atol (bas_line_str) < 1 ) // basic starts at line 1
                continue;
            line_save_long = atol (bas_line_str) ;
            bas_str = temp_point + 2;
            strncpy(line_save_str,bas_str,BUFSIZE);
            last_tagged_line = t;
        }
	
        // Only report with helpful info if we saw the basic line number
        // in the last 8 assembly lines. We only want to report on asm
        // that was generated from basic code.
        if ((t==asm_line_number)&&(last_tagged_line > 0) && ((t-last_tagged_line) < 8) )
        {
            printf("    The likely source is line %ld in your basic source code:\n",line_save_long);
            printf("    %s\n",line_save_str);
            fclose(asm_filehandle);
            return;
        }
    }
    fclose(asm_filehandle);
    return;
}

void removeCR (char *string)
{
    char *CR;
    if (string == 0)
        return;
    CR = strrchr (string, (unsigned char) 0x0A);
    if (CR != NULL)
        *CR = 0;
    CR = strrchr (string, (unsigned char) 0x0D);
    if (CR != NULL)
        *CR = 0;
}

