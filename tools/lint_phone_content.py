"""Validate author-editable phone data and dialogue links before launching Godot."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / 'godot'

def read(path):
    return json.loads((GODOT / path).read_text(encoding='utf-8'))

def require(ok, where, reason):
    if not ok:
        raise ValueError(f'{where}: {reason}')

def text(value, where):
    require(isinstance(value, str) and bool(value.strip()), where, 'expected nonempty text')

def asset(path, where):
    require(isinstance(path, str) and path.startswith('res://'), where, 'expected res:// asset')
    require((GODOT / path[6:]).is_file(), where, f'missing asset {path}')

def flags(value, where):
    require(isinstance(value, dict), where, 'expected flag dictionary')
    for key, item in value.items():
        text(key, where)
        require(type(item) in (str, int, float, bool), where, f'flag {key} must be scalar')

def graph(definition, where, call=False):
    nodes = definition.get('nodes', {})
    require(isinstance(nodes, dict) and nodes, where, 'expected nodes')
    entry = definition.get('entry')
    require(entry in nodes, where, f'entry {entry!r} is missing')
    edges = {}
    for key, node in nodes.items():
        place = f'{where}/{key}'
        text(key, place)
        require(isinstance(node, dict), place, 'expected node dictionary')
        require(not ('next' in node and 'choices' in node), place, 'use next or choices')
        for message in node.get('messages', []):
            require(isinstance(message, dict), place, 'message must be a dictionary')
            text(message.get('text'), place)
            require(message.get('sender', 'contact') in ('contact', 'self'), place, 'invalid sender')
        if 'text' in node:
            text(node['text'], place)
        options = node.get('choices', [])
        require(isinstance(options, list), place, 'choices must be an array')
        if 'choices' in node:
            require(0 < len(options) <= 4, place, 'phone choices need 1–4 options')
        seen = set()
        links = []
        if 'next' in node:
            links.append(node['next'])
        for option in options:
            require(isinstance(option, dict), place, 'choice must be a dictionary')
            text(option.get('id'), place)
            require(option['id'] not in seen, place, f'duplicate choice {option["id"]}')
            seen.add(option['id'])
            text(option.get('text'), place)
            if 'reply' in option:
                text(option['reply'], place)
            flags(option.get('effects', {}), place)
            flags(option.get('requires', {}), place)
            require(not call or not option.get('requires'), place, 'call choices do not support requires')
            # Empty next finishes a message thread; call choices must lead to a caption node.
            if call:
                require(bool(option.get('next')), place, 'call choice needs a next node')
            if option.get('next'):
                links.append(option['next'])
        for target in links:
            require(target in nodes, place, f'dangling link {target!r}')
        edges[key] = links
    visited = set()
    def visit(key):
        if key in visited:
            return
        visited.add(key)
        for target in edges[key]:
            visit(target)
    visit(entry)
    for extra in definition.get('scenario_entries', []):
        require(extra in nodes, where, f'missing scenario entry {extra}')
        visit(extra)
    require(visited == set(nodes), where, f'unreachable nodes {set(nodes)-visited}')
    # Immediate next chains must terminate or reach a player choice within the runtime guard.
    for key in nodes:
        chain = set()
        cursor = key
        while cursor and 'choices' not in nodes[cursor]:
            require(cursor not in chain and len(chain) < 63, where, 'automatic next cycle / chain too long')
            chain.add(cursor)
            cursor = nodes[cursor].get('next')

def main():
    profiles = read('resources/phone/profiles.json')
    content = read('resources/phone/demo.json')
    catalog = read('resources/story/branch_catalog.json')
    require(profiles.get('schema_version') == content.get('schema_version') == 1, 'phone', 'unsupported schema')
    playable = {p['id'] for p in catalog['characters'] if p['playable']}
    profile_ids = [p['id'] for p in profiles['profiles']]
    require(len(profile_ids) == len(set(profile_ids)) == 9 and set(profile_ids) == playable, 'profiles', 'exactly the nine playable heroes are required')
    for profile in profiles['profiles']:
        where = profile['id']
        text(profile.get('name'), where)
        for field in ('case_color', 'accent'):
            require(len(profile[field]) == 6 and all(c in '0123456789abcdefABCDEF' for c in profile[field]), where, f'invalid {field}')
        for field in ('case_sprite', 'wallpaper'):
            asset(profile.get(field), where)
        require(profile.get('minigame', {}).get('implemented') is (where in ['artem','alyona']), where, 'only Artem and Alyona games are implemented')
        text(profile['minigame'].get('concept'), where)
    for key, definition in content['conversations'].items():
        graph(definition, 'conversation/'+key)
    for key, definition in content['calls'].items():
        if definition.get('kind') == 'free':
            continue
        if definition.get('kind') == 'embedded':
            graph(definition, 'call/'+key, call=True)
        else:
            require(definition.get('kind') == 'dialogic', key, 'unknown call kind')
            asset(definition.get('timeline'), key)
    contact_ids = set(profile_ids) | {'company', 'partner'}
    custom_ids = set()
    for contact in content.get('contacts', []):
        text(contact.get('id'), 'contact')
        text(contact.get('name'), contact['id'])
        require(type(contact.get('callable', True)) is bool, contact['id'], 'callable must be boolean')
        require(contact['id'] not in contact_ids | custom_ids, contact['id'], 'duplicate contact')
        custom_ids.add(contact['id'])
    contact_ids |= custom_ids
    family = read('resources/story/ambient_cast.json')
    thread_ids = {'meetup', 'company'} | {t['id'] for t in family['draft_private_threads'].values()}
    for thread in content.get('threads', []):
        where = thread.get('id', '?')
        text(where, 'thread')
        require(where not in thread_ids, where, 'duplicate thread')
        thread_ids.add(where)
        owners = thread.get('owners')
        require(isinstance(owners, list) and owners and all(p in playable | {'*'} for p in owners), where, 'invalid owners')
        require(thread.get('contact') in contact_ids, where, 'unknown contact')
        require(thread.get('conversation', '') in set(content['conversations']) | {''}, where, 'unknown conversation')
        for message in thread.get('messages', []):
            text(message.get('body'), where)
            require(message.get('sender', 'contact') in ('contact', 'self'), where, 'invalid sender')
            require(message.get('image', '') in ('', 'meme'), where, 'unknown image')
    for key, event in content['events'].items():
        kind = event.get('kind')
        require(kind in ('message', 'news', 'call', 'battery', 'power'), key, 'unknown event kind')
        if kind == 'message':
            require(event.get('thread') in thread_ids, key, 'unknown thread')
            text(event.get('text'), key)
            require(event.get('sender', 'contact') in ('contact', 'self'), key, 'invalid sender')
        elif kind == 'call':
            require(event.get('call') in content['calls'], key, 'unknown call')
        elif kind == 'battery':
            require(type(event.get('value')) is int and 0 <= event['value'] <= 100, key, 'battery outside 0–100')
        elif kind == 'power':
            require(type(event.get('value')) is bool, key, 'power must be boolean')
    for article in [*content.get('news_seed', []), *(e for e in content['events'].values() if e['kind'] == 'news')]:
        for field in ('title', 'body', 'source', 'category'):
            text(article.get(field), 'news/'+field)
        require(type(article.get('story')) is bool, 'news', 'story marker must be boolean')
    print(f'PHONE_CONTENT_PASS: {len(profile_ids)} profiles, {len(content["conversations"])} message graph, {len(content["calls"])} call graphs, {len(thread_ids)} thread IDs; links, assets and data types valid')

if __name__ == '__main__':
    main()
