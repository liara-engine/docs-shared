/**
 * Liara Engine — what Starlight gets wrong about a page: its "Edit page" link,
 * and the names of the sidebar groups.
 *
 * Starlight appends the path of a page to a base URL. That path is the one
 * the builder image knows, `src/content/docs/guides/…`, where build-docs.sh
 * copied the page, and no repository has such a directory. So the link is
 * computed here instead, from where the page was copied from.
 *
 * A generated group is labelled with the name of its directory, as in
 * "getting-started". It takes the title of the directory's index page, or the
 * name in plain words when the directory has no such page.
 */
import { getCollection } from 'astro:content';
import { defineRouteMiddleware } from '@astrojs/starlight/route-data';
import { SECTION_LABELS } from './components/breadcrumbs.js';
import { editUrl, parseBase, SECTIONS } from './index.mjs';

const { repo } = parseBase(import.meta.env.BASE_URL);

let titles;

/** Page titles by id. A directory's index page has the directory as its id. */
function pageTitles() {
    titles ??= getCollection('docs')
        .then((pages) => new Map(pages.map((page) => [page.id, page.data.title])));
    return titles;
}

function inPlainWords(directory) {
    const words = directory.replaceAll('-', ' ');
    return words.charAt(0).toUpperCase() + words.slice(1);
}

/** `entries` is fresh for every page, so a label is still a directory name. */
function nameGroups(entries, parent, pages) {
    for (const entry of entries) {
        if (entry.type !== 'group') continue;
        const path = `${parent}/${entry.label}`;
        nameGroups(entry.entries, path, pages);
        entry.label = pages.get(path) ?? inPlainWords(entry.label);
    }
}

export const onRequest = defineRouteMiddleware(async (context) => {
    const route = context.locals.starlightRoute;

    const guide = route.sidebar.find(
        (entry) => entry.type === 'group' && entry.label === SECTION_LABELS[SECTIONS.guide]);
    if (guide) nameGroups(guide.entries, SECTIONS.guide, await pageTitles());

    // `editUrl: false` in the front matter is a page that is nobody's file.
    if (route.entry.data.editUrl === false) return;

    const url = editUrl(repo, route.entry.filePath);
    route.editUrl = url ? new URL(url) : undefined;
});
