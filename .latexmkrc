$makeindex = 'makeindex -q -s gind.ist %O -o %D %S';

add_cus_dep('glo', 'gls', 0, 'makeglossary');

sub makeglossary {
    system("makeindex -q -s gglo.ist -o \"$_[0].gls\" \"$_[0].glo\"");
}