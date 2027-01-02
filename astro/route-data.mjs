/**
 * Liara Engine — the "Edit page" link.
 *
 * Starlight appends the path of a page to a base URL. That path is the one
 * the builder image knows, `src/content/docs/guides/…`, where build-docs.sh
 * copied the page, and no repository has such a directory. So the link is
 * computed here instead, from where the page was copied from.
 */
import { defineRouteMiddleware } from '@astrojs/starlight/route-data';
import { editUrl, parseBase } from './index.mjs';

const { repo } = parseBase(import.meta.env.BASE_URL);

export const onRequest = defineRouteMiddleware((context) => {
    const route = context.locals.starlightRoute;
    // `editUrl: false` in the front matter is a page that is nobody's file.
    if (route.entry.data.editUrl === false) return;

    const url = editUrl(repo, route.entry.filePath);
    route.editUrl = url ? new URL(url) : undefined;
});
