/**
 * @file
 * @brief Translation of text at the point where it is displayed.
 *
 * Game logic keeps working with the English text; only what is shown to the
 * player goes through these functions. They return their argument unchanged
 * when the language has no display translation, or the text is unknown.
**/

#pragma once

#include <string>

#include "format.h"

using std::string;

bool loc_active();

/// Translate plain text (one or more lines; surrounding spaces are kept).
string loc(const string &text);

/// Translate text that may contain colour tags, such as a message.
string loc_tagged(const string &text);

/// Translate text with colour tags, keeping the colours.
string loc_markup(const string &text);

/// Translate each run of text separately, keeping the colours.
formatted_string loc(const formatted_string &fs);

/// The end of a game: causes of death, scores (one or more lines).
string loc_death(const string &text);

/// The character dump (whole lines).
string loc_dump(const string &text);

/// The text of a note.
string loc_note(const string &text);

/// A caption of the status panel: translated, padded or cut to its old width.
string loc_caption(const char *text);
